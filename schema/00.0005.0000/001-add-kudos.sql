CREATE TABLE IF NOT EXISTS "__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL,
    CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId")
);

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222131217_InitialSocialSchema') THEN
    CREATE TABLE deleted_users (
        id uuid NOT NULL,
        deleted_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_deleted_users" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222131217_InitialSocialSchema') THEN
    CREATE TABLE outbox_messages (
        id uuid NOT NULL,
        type character varying(500) NOT NULL,
        content text NOT NULL,
        occurred_at_utc timestamp with time zone NOT NULL,
        processed_at_utc timestamp with time zone,
        error text,
        attempt_count integer NOT NULL DEFAULT 0,
        next_attempt_at_utc timestamp with time zone,
        CONSTRAINT "PK_outbox_messages" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222131217_InitialSocialSchema') THEN
    CREATE TABLE processed_messages (
        message_id uuid NOT NULL,
        processed_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_processed_messages" PRIMARY KEY (message_id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222131217_InitialSocialSchema') THEN
    CREATE INDEX ix_outbox_messages_processed_at_utc ON outbox_messages (processed_at_utc, next_attempt_at_utc);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222131217_InitialSocialSchema') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261222131217_InitialSocialSchema', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE TABLE follows (
        id uuid NOT NULL,
        follower_id uuid NOT NULL,
        followee_id uuid NOT NULL,
        status character varying(20) NOT NULL,
        requested_at_utc timestamp with time zone NOT NULL,
        accepted_at_utc timestamp with time zone,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_follows" PRIMARY KEY (id),
        CONSTRAINT ck_follows_not_self CHECK (follower_id <> followee_id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE TABLE profile_directory (
        user_id uuid NOT NULL,
        visibility character varying(20) NOT NULL,
        last_event_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_profile_directory" PRIMARY KEY (user_id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE INDEX ix_follows_followee_accepted ON follows (followee_id, accepted_at_utc DESC) WHERE status = 'Accepted';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE INDEX ix_follows_followee_pending ON follows (followee_id, requested_at_utc DESC) WHERE status = 'Pending';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE INDEX ix_follows_follower_accepted ON follows (follower_id, accepted_at_utc DESC) WHERE status = 'Accepted';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE INDEX ix_follows_follower_pending ON follows (follower_id) WHERE status = 'Pending';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    CREATE UNIQUE INDEX ux_follows_pair ON follows (follower_id, followee_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222150106_AddFollowsAndProfileDirectory') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261222150106_AddFollowsAndProfileDirectory', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222181004_AddBlocks') THEN
    CREATE TABLE blocks (
        id uuid NOT NULL,
        blocker_id uuid NOT NULL,
        blocked_id uuid NOT NULL,
        blocked_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_blocks" PRIMARY KEY (id),
        CONSTRAINT ck_blocks_not_self CHECK (blocker_id <> blocked_id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222181004_AddBlocks') THEN
    CREATE INDEX ix_blocks_blocked ON blocks (blocked_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222181004_AddBlocks') THEN
    CREATE UNIQUE INDEX ux_blocks_pair ON blocks (blocker_id, blocked_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222181004_AddBlocks') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261222181004_AddBlocks', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222215407_AddFeedAscents') THEN
    CREATE TABLE feed_ascents (
        ascent_id uuid NOT NULL,
        user_id uuid NOT NULL,
        peak_id uuid NOT NULL,
        peak_name character varying(200),
        peak_altitude_m integer,
        ascent_date date NOT NULL,
        visibility character varying(20) NOT NULL,
        moderation_status character varying(20) NOT NULL DEFAULT 'Visible',
        registered_at_utc timestamp with time zone,
        is_deleted boolean NOT NULL,
        last_event_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_feed_ascents" PRIMARY KEY (ascent_id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222215407_AddFeedAscents') THEN
    CREATE INDEX ix_feed_ascents_peak ON feed_ascents (peak_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222215407_AddFeedAscents') THEN
    CREATE INDEX ix_feed_ascents_public_peak ON feed_ascents (user_id, peak_id) WHERE NOT is_deleted AND moderation_status = 'Visible' AND visibility = 'Public';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222215407_AddFeedAscents') THEN
    CREATE INDEX ix_feed_ascents_user_registered ON feed_ascents (user_id, registered_at_utc DESC, ascent_id DESC) WHERE NOT is_deleted AND moderation_status = 'Visible' AND visibility <> 'Private' AND registered_at_utc IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222215407_AddFeedAscents') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261222215407_AddFeedAscents', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222224714_AddKudos') THEN
    CREATE TABLE kudos (
        id uuid NOT NULL,
        ascent_id uuid NOT NULL,
        user_id uuid NOT NULL,
        given_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_kudos" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222224714_AddKudos') THEN
    CREATE INDEX ix_kudos_user ON kudos (user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222224714_AddKudos') THEN
    CREATE UNIQUE INDEX ux_kudos_pair ON kudos (ascent_id, user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222224714_AddKudos') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261222224714_AddKudos', '10.0.10');
    END IF;
END $EF$;
COMMIT;

