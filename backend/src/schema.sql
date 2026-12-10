BEGIN;

CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text UNIQUE NOT NULL,
  display_name text NOT NULL,
  password_hash text NOT NULL,
  favorite_sports text[] NOT NULL DEFAULT '{}',
  favorite_teams text[] NOT NULL DEFAULT '{}',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS articles (
  id text PRIMARY KEY,
  category text NOT NULL CHECK (category IN ('Football', 'Esports')),
  title text NOT NULL,
  summary text NOT NULL,
  tags text[] NOT NULL DEFAULT '{}',
  published_at timestamptz NOT NULL,
  details jsonb NOT NULL DEFAULT '{}',
  simulated boolean NOT NULL DEFAULT false
);
CREATE INDEX IF NOT EXISTS articles_published_idx ON articles (published_at DESC, id);

CREATE TABLE IF NOT EXISTS article_comments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id text NOT NULL REFERENCES articles(id),
  user_id uuid NOT NULL REFERENCES users(id),
  content text NOT NULL CHECK (char_length(content) BETWEEN 1 AND 300),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS comments_article_idx
  ON article_comments (article_id, created_at DESC, id DESC);

CREATE TABLE IF NOT EXISTS matches (
  id text PRIMARY KEY,
  sport_type text NOT NULL CHECK (sport_type IN ('Football', 'Esports')),
  league text NOT NULL,
  start_time timestamptz NOT NULL,
  status text NOT NULL CHECK (status IN ('LIVE', 'UPCOMING', 'FINISHED')),
  simulated boolean NOT NULL DEFAULT false,
  revision integer NOT NULL DEFAULT 0,
  details jsonb NOT NULL DEFAULT '{}'
);
CREATE INDEX IF NOT EXISTS matches_start_idx ON matches (start_time);

ALTER TABLE matches ADD COLUMN IF NOT EXISTS visible boolean NOT NULL DEFAULT true;

CREATE TABLE IF NOT EXISTS match_comments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id text NOT NULL REFERENCES matches(id),
  user_id uuid NOT NULL REFERENCES users(id),
  content text NOT NULL CHECK (char_length(content) BETWEEN 1 AND 300),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS match_comments_history_idx
  ON match_comments (match_id, created_at DESC, id DESC);

CREATE TABLE IF NOT EXISTS highlights (
  youtube_id text PRIMARY KEY CHECK (youtube_id ~ '^[A-Za-z0-9_-]{11}$'),
  title text NOT NULL,
  league text NOT NULL,
  channel text NOT NULL,
  published_at timestamptz NOT NULL
);

ALTER TABLE highlights
  ADD COLUMN IF NOT EXISTS category text NOT NULL DEFAULT 'Football'
  CHECK (category IN ('Football', 'Esports'));

ALTER TABLE highlights
  ADD COLUMN IF NOT EXISTS game text NOT NULL DEFAULT 'Football'
  CHECK (game IN ('Football', 'LoL', 'Valorant', 'AoV'));

CREATE INDEX IF NOT EXISTS highlights_published_idx
  ON highlights (published_at DESC, youtube_id);
CREATE INDEX IF NOT EXISTS highlights_category_idx
  ON highlights (category, published_at DESC, youtube_id);
CREATE INDEX IF NOT EXISTS highlights_game_idx
  ON highlights (game, published_at DESC, youtube_id);

CREATE TABLE IF NOT EXISTS push_subscriptions (
  token text PRIMARY KEY,
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  team_ids text[] NOT NULL DEFAULT '{}',
  team_names text[] NOT NULL DEFAULT '{}',
  league_slugs text[] NOT NULL DEFAULT '{}',
  league_names text[] NOT NULL DEFAULT '{}',
  reminder_minutes smallint NOT NULL DEFAULT 30 CHECK (reminder_minutes IN (15, 30)),
  notify_reminder boolean NOT NULL DEFAULT true,
  notify_started boolean NOT NULL DEFAULT true,
  notify_goals boolean NOT NULL DEFAULT true,
  notify_ended boolean NOT NULL DEFAULT true,
  notify_highlights boolean NOT NULL DEFAULT true,
  notify_news boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS push_subscriptions_user_idx ON push_subscriptions (user_id);

CREATE TABLE IF NOT EXISTS notification_deliveries (
  delivery_key text PRIMARY KEY,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS notification_deliveries_created_idx
  ON notification_deliveries (created_at);

COMMIT;
