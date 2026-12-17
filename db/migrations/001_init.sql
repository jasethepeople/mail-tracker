CREATE TABLE users (
  id UUID PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE messages (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  subject TEXT NOT NULL,
  body_html TEXT NOT NULL,
  body_text TEXT,
  status TEXT NOT NULL CHECK (status IN ('ready', 'sending', 'sent', 'failed')),
  sent_at TIMESTAMPTZ,
  last_error TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE recipients (
  id UUID PRIMARY KEY,
  message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  token_hash CHAR(64) NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (message_id, email)
);

CREATE TABLE links (
  id UUID PRIMARY KEY,
  recipient_id UUID NOT NULL REFERENCES recipients(id) ON DELETE CASCADE,
  original_url TEXT NOT NULL,
  token_hash CHAR(64) NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (recipient_id, original_url)
);

CREATE TABLE events (
  id BIGSERIAL PRIMARY KEY,
  recipient_id UUID NOT NULL REFERENCES recipients(id) ON DELETE CASCADE,
  link_id UUID REFERENCES links(id) ON DELETE SET NULL,
  type TEXT NOT NULL CHECK (type IN ('open', 'click')),
  url TEXT,
  ip INET,
  user_agent VARCHAR(512),
  is_probable_bot BOOLEAN NOT NULL DEFAULT FALSE,
  bot_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE app_settings (
  singleton BOOLEAN PRIMARY KEY DEFAULT TRUE CHECK (singleton = TRUE),
  retention_days INTEGER NOT NULL DEFAULT 90 CHECK (retention_days BETWEEN 1 AND 3650),
  store_ip BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO app_settings (singleton, retention_days, store_ip)
VALUES (TRUE, 90, FALSE);

CREATE INDEX messages_user_created_idx ON messages (user_id, created_at DESC);
CREATE INDEX recipients_message_idx ON recipients (message_id);
CREATE INDEX events_recipient_created_idx ON events (recipient_id, created_at DESC);
CREATE INDEX events_type_created_idx ON events (type, created_at DESC);
CREATE INDEX events_ip_idx ON events (ip) WHERE ip IS NOT NULL;
