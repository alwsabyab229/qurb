import { BadRequestException, Injectable, UnauthorizedException, ServiceUnavailableException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { OAuth2Client } from 'google-auth-library';
import { createHash, randomBytes, randomInt, timingSafeEqual } from 'node:crypto';
import { DatabaseService } from '../database/database.service';

const sha256 = (value: string): string => createHash('sha256').update(value).digest('hex');
const safeEqual = (a: string, b: string): boolean => {
  const left = Buffer.from(a);
  const right = Buffer.from(b);
  return left.length === right.length && timingSafeEqual(left, right);
};

@Injectable()
export class AuthService {
  private readonly google = new OAuth2Client();

  constructor(private readonly db: DatabaseService, private readonly jwt: JwtService) {}

  private requireDatabase(): void {
    if (!this.db.isConfigured()) throw new ServiceUnavailableException('قاعدة البيانات غير مهيأة');
  }

  private async issue(user: { id: string; role: string; status: string; phone_e164?: string | null; email?: string | null }) {
    if (user.status !== 'active') throw new UnauthorizedException('الحساب غير نشط');
    const accessToken = await this.jwt.signAsync({ sub: user.id, role: user.role });
    return { accessToken, tokenType: 'Bearer', expiresIn: 3600, user: { id: user.id, role: user.role, phone: user.phone_e164 ?? null, email: user.email ?? null } };
  }

  async googleSignIn(idToken: string) {
    this.requireDatabase();
    const audience = process.env.GOOGLE_CLIENT_ID;
    if (!audience) throw new ServiceUnavailableException('تسجيل Google غير مهيأ بعد');
    if (typeof idToken !== 'string' || idToken.length < 100 || idToken.length > 10000) throw new BadRequestException('رمز Google غير صالح');
    let payload;
    try {
      const ticket = await this.google.verifyIdToken({ idToken, audience });
      payload = ticket.getPayload();
    } catch {
      throw new UnauthorizedException('تعذر التحقق من حساب Google');
    }
    if (!payload?.sub || !payload.email || payload.email_verified !== true) throw new UnauthorizedException('حساب Google غير موثق');
    const rows = await this.db.query<{id:string;role:string;status:string;phone_e164:string|null;email:string|null}>(
      `INSERT INTO users (google_sub, email, full_name)
       VALUES ($1,$2,$3)
       ON CONFLICT (google_sub) WHERE google_sub IS NOT NULL
       DO UPDATE SET email=EXCLUDED.email, full_name=COALESCE(users.full_name,EXCLUDED.full_name), updated_at=now()
       RETURNING id,role,status,phone_e164,email`,
      [payload.sub, payload.email, payload.name ?? null],
    );
    return this.issue(rows[0]);
  }

  async createWhatsAppChallenge(phone: string) {
    this.requireDatabase();
    if (typeof phone !== 'string' || !/^\+967\d{8,9}$/.test(phone)) throw new BadRequestException('أدخل رقم يمني بصيغة دولية مثل +9677XXXXXXXX');
    const recent = await this.db.query<{count:string}>(\n      `SELECT count(*)::text AS count FROM whatsapp_phone_challenges WHERE phone_e164=$1 AND created_at>now()-interval '15 minutes'`,\n      [phone],\n    );\n    if (Number(recent[0]?.count ?? 0) >= 3) throw new UnauthorizedException('تجاوزت عدد محاولات التحقق؛ حاول بعد 15 دقيقة');\n    const code = String(randomInt(10000000, 99999999));
    const pollSecret = randomBytes(32).toString('base64url');
    const rows = await this.db.query<{id:string;expires_at:Date}>(
      `INSERT INTO whatsapp_phone_challenges(phone_e164,code_hash,poll_secret_hash,expires_at)
       VALUES($1,$2,$3,now()+interval '5 minutes') RETURNING id,expires_at`,
      [phone, sha256(code), sha256(pollSecret)],
    );
    return { challengeId: rows[0].id, verificationCode: code, pollSecret, expiresIn: 300,
      instructions: 'أرسل رسالة واتساب بنفسك إلى رقم قُرْب المرتبط بـ Cloud API، واكتب رمز التحقق كما هو. لا تشارك الرمز مع أي شخص.' };
  }

  async receiveWhatsAppMessage(phone: string, message: string, phoneNumberId: string) {
    this.requireDatabase();
    const expectedPhoneNumberId = process.env.WHATSAPP_PHONE_NUMBER_ID;
    if (!expectedPhoneNumberId || !safeEqual(phoneNumberId, expectedPhoneNumberId)) return;
    if (!/^\+?\d{8,15}$/.test(phone) || typeof message !== 'string') return;
    const normalizedPhone = phone.startsWith('+') ? phone : `+${phone}`;
    const rows = await this.db.query<{id:string}>(
      `SELECT id FROM whatsapp_phone_challenges
       WHERE phone_e164=$1 AND code_hash=$2 AND verified_at IS NULL
         AND consumed_at IS NULL AND expires_at>now() AND attempts<5
       ORDER BY created_at DESC LIMIT 1`,
      [normalizedPhone, sha256(message.trim())],
    );
    if (!rows[0]) {
      await this.db.query(
        `UPDATE whatsapp_phone_challenges SET attempts=attempts+1
         WHERE phone_e164=$1 AND verified_at IS NULL AND consumed_at IS NULL AND expires_at>now()`,
        [normalizedPhone],
      );
      return;
    }
    await this.db.query(
      'UPDATE whatsapp_phone_challenges SET verified_at=now() WHERE id=$1 AND verified_at IS NULL',
      [rows[0].id],
    );
  }

  async pollWhatsAppChallenge(challengeId: string, pollSecret: string) {
    this.requireDatabase();
    if (!/^[0-9a-f-]{36}$/i.test(challengeId) || typeof pollSecret !== 'string' || pollSecret.length < 32) {
      throw new BadRequestException('طلب التحقق غير صالح');
    }
    const rows = await this.db.query<{id:string;phone_e164:string;verified_at:Date|null;expires_at:Date;consumed_at:Date|null}>(
      'SELECT id,phone_e164,verified_at,expires_at,consumed_at FROM whatsapp_phone_challenges WHERE id=$1 AND poll_secret_hash=$2',
      [challengeId, sha256(pollSecret)],
    );
    const challenge = rows[0];
    if (!challenge || challenge.consumed_at || new Date(challenge.expires_at).getTime() <= Date.now()) {
      throw new UnauthorizedException('انتهت صلاحية طلب التحقق؛ ابدأ من جديد');
    }
    if (!challenge.verified_at) return { verified: false, status: 'pending' };
    const users = await this.db.query<{id:string;role:string;status:string;phone_e164:string|null;email:string|null}>(
      `INSERT INTO users(phone_e164) VALUES($1)
       ON CONFLICT(phone_e164) DO UPDATE SET updated_at=now()
       RETURNING id,role,status,phone_e164,email`,
      [challenge.phone_e164],
    );
    await this.db.query('UPDATE whatsapp_phone_challenges SET consumed_at=now() WHERE id=$1 AND consumed_at IS NULL', [challenge.id]);
    return { verified: true, ...(await this.issue(users[0])) };
  }

  verifyWebhookToken(token: string): boolean {
    const expected = process.env.WHATSAPP_WEBHOOK_VERIFY_TOKEN;
    return !!expected && typeof token === 'string' && safeEqual(token, expected);
  }
}
