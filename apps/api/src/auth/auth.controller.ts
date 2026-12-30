import { Body, Controller, Post } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthService } from './auth.service';

@ApiTags('Authentication')
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('google')
  @ApiOperation({ summary: 'تسجيل الدخول بواسطة Google ID token' })
  google(@Body() body: { idToken: string }) {
    return this.auth.googleSignIn(body?.idToken);
  }

  @Post('whatsapp/challenge')
  @ApiOperation({ summary: 'إنشاء طلب إثبات ملكية رقم عبر رسالة واتساب يرسلها المستخدم' })
  createWhatsAppChallenge(@Body() body: { phone: string }) {
    return this.auth.createWhatsAppChallenge(body?.phone);
  }

  @Post('whatsapp/poll')
  @ApiOperation({ summary: 'استطلاع نتيجة إثبات رقم واتساب' })
  pollWhatsAppChallenge(@Body() body: { challengeId: string; pollSecret: string }) {
    return this.auth.pollWhatsAppChallenge(body?.challengeId, body?.pollSecret);
  }
}
