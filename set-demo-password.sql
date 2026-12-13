-- LOCAL DEVELOPMENT ONLY. Changes the passwords of the eight DATH_17 demo accounts.
-- BCrypt hash of 123456 (cost 10); not suitable for public/production use.
START TRANSACTION;
UPDATE users
SET password_hash = '$2b$10$gFXjBLUqIvy.ZyKAIbaauOal43.CfIXEc8ZqMs8Juwg6pZzpsdkbO'
WHERE username IN (
    'admin',
    'lecturer01',
    'lecturer02',
    'lecturer03',
    'student01',
    'student02',
    'student03',
    'student04'
);
SELECT ROW_COUNT() AS accounts_updated;
COMMIT;
SELECT username, role, status FROM users ORDER BY role, username;
