-- Google identity and user-initiated WhatsApp phone proof. No SMS provider or paid OTP sending.
ALTER TABLE users ALTER COLUMN phone_e164 DROP NOT NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS google_sub varchar(255);
ALTER TABLE users ADD COLUMN IF NOT EXISTS email varchar(320);
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_google_sub_unique ON users(google_sub) WHERE google_sub IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email_unique ON users(lower(email)) WHERE email IS NOT NULL;

CREATE TABLE IF NOT EXISTS whatsapp_phone_challenges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_e164 varchar(20) NOT NULL,
  code_hash char(64) NOT NULL,
  poll_secret_hash char(64) NOT NULL,
  expires_at timestamptz NOT NULL,
  verified_at timestamptz,
  consumed_at timestamptz,
  attempts integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_whatsapp_challenges_phone_created
  ON whatsapp_phone_challenges(phone_e164, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_whatsapp_challenges_expiry
  ON whatsapp_phone_challenges(expires_at);
