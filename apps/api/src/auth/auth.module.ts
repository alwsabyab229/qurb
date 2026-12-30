import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { WhatsAppWebhookController } from './whatsapp-webhook.controller';

@Module({
  imports: [JwtModule.register({ secret: process.env.JWT_ACCESS_SECRET, signOptions: { expiresIn: '1h' } })],
  controllers: [AuthController, WhatsAppWebhookController],
  providers: [AuthService],
  exports: [AuthService],
})
export class AuthModule {}
