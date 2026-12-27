-- Table used by the "forgot password" feature.
-- Run it once on your local database, for example:
--   mysql -u root -p cvmatch_db < database/password_reset_codes.sql
-- The backend checks its tables at startup and will not start without this one.

CREATE TABLE IF NOT EXISTS password_reset_codes (
    id         BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    user_id    BIGINT       NOT NULL UNIQUE, -- one active code per user
    code_hash  VARCHAR(255) NOT NULL,        -- BCrypt hash, never the code itself
    attempts   INT          NOT NULL DEFAULT 0,
    created_at DATETIME     NOT NULL,
    expires_at DATETIME     NOT NULL,
    CONSTRAINT fk_password_reset_codes_user
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);
