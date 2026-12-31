import { Controller, Get, Post, Query, Req, Res, UnauthorizedException } from '@nestjs/common';
import { ApiExcludeEndpoint, ApiTags } from '@nestjs/swagger';
import { createHmac, timingSafeEqual } from 'node:crypto';
import type { Request, Response } from 'express';
import { AuthService } from './auth.service';

@ApiTags('WhatsApp Webhook')
@Controller('webhooks/whatsapp')
export class WhatsAppWebhookController {
  constructor(private readonly auth: AuthService) {}

  @Get()
  @ApiExcludeEndpoint()
  verify(@Query('hub.mode') mode: string, @Query('hub.verify_token') token: string, @Query('hub.challenge') challenge: string, @Res() res: Response) {
    if (mode !== 'subscribe' || !this.auth.verifyWebhookToken(token) || !challenge) throw new UnauthorizedException();
    return res.status(200).send(challenge);
  }

  @Post()
  @ApiExcludeEndpoint()
  async receive(@Req() req: Request & { rawBody?: Buffer }, @Res() res: Response) {
    const appSecret = process.env.META_APP_SECRET;
    const signature = req.header('x-hub-signature-256') ?? '';
    if (!appSecret || !req.rawBody || !/^sha256=[a-f0-9]{64}$/i.test(signature)) throw new UnauthorizedException();
    const expected = 'sha256=' + createHmac('sha256', appSecret).update(req.rawBody).digest('hex');
    const a = Buffer.from(signature);
    const b = Buffer.from(expected);
    if (a.length !== b.length || !timingSafeEqual(a, b)) throw new UnauthorizedException();
    const body = req.body as any;
    for (const entry of body?.entry ?? []) {
      for (const change of entry?.changes ?? []) {
        const value = change?.value;
        const phoneNumberId = value?.metadata?.phone_number_id;
        for (const message of value?.messages ?? []) {
          if (message?.type === 'text' && message?.from && message?.text?.body) {
            await this.auth.receiveWhatsAppMessage(String(message.from), String(message.text.body), String(phoneNumberId ?? ''));
          }
        }
      }
    }
    return res.status(200).send('EVENT_RECEIVED');
  }
}
