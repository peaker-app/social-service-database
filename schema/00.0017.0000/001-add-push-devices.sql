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

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    ALTER TABLE profile_directory ADD moderation_status character varying(20) NOT NULL DEFAULT 'Visible';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE TABLE moderation_actions (
        id uuid NOT NULL,
        action character varying(20) NOT NULL,
        target_type character varying(20) NOT NULL,
        target_id uuid NOT NULL,
        target_owner_id uuid NOT NULL,
        reason character varying(30) NOT NULL,
        statement character varying(2000) NOT NULL,
        actor_id uuid NOT NULL,
        report_id uuid,
        occurred_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_moderation_actions" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE TABLE notifications (
        id uuid NOT NULL,
        recipient_id uuid NOT NULL,
        type character varying(30) NOT NULL,
        actor_id uuid,
        subject_type character varying(30) NOT NULL,
        subject_id uuid NOT NULL,
        payload jsonb NOT NULL,
        read_at_utc timestamp with time zone,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_notifications" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE TABLE reports (
        id uuid NOT NULL,
        target_type character varying(20),
        target_id uuid,
        target_ascent_id uuid,
        target_owner_id uuid,
        source character varying(20) NOT NULL,
        reporter_id uuid,
        notifier_name character varying(120),
        notifier_email character varying(320),
        notifier_locale character varying(10),
        reason character varying(30) NOT NULL,
        details character varying(2000),
        content_url character varying(500),
        status character varying(20) NOT NULL,
        resolution character varying(20),
        assigned_to uuid,
        resolved_at_utc timestamp with time zone,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_reports" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE INDEX ix_moderation_actions_occurred ON moderation_actions (occurred_at_utc DESC, id DESC);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE INDEX ix_moderation_actions_target ON moderation_actions (target_type, target_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE INDEX ix_notifications_recipient ON notifications (recipient_id, id DESC);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE INDEX ix_reports_notifier_resolved ON reports (resolved_at_utc) WHERE notifier_email IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE INDEX ix_reports_reporter_created ON reports (reporter_id, created_at_utc) WHERE reporter_id IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE INDEX ix_reports_status_created ON reports (status, created_at_utc, id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE UNIQUE INDEX ux_reports_reporter_target ON reports (reporter_id, target_type, target_id) WHERE reporter_id IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE FUNCTION moderation_actions_reject_change() RETURNS trigger LANGUAGE plpgsql AS $$
    BEGIN
        RAISE EXCEPTION 'moderation_actions solo admite inserciones' USING ERRCODE = 'insufficient_privilege';
    END;
    $$;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE TRIGGER tr_moderation_actions_immutable
    BEFORE UPDATE OR DELETE ON moderation_actions
    FOR EACH ROW EXECUTE FUNCTION moderation_actions_reject_change();
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    CREATE TRIGGER tr_moderation_actions_no_truncate
    BEFORE TRUNCATE ON moderation_actions
    FOR EACH STATEMENT EXECUTE FUNCTION moderation_actions_reject_change();
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261222234513_AddModeration') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261222234513_AddModeration', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223112711_AddComments') THEN
    CREATE TABLE comments (
        id uuid NOT NULL,
        ascent_id uuid NOT NULL,
        author_id uuid NOT NULL,
        body character varying(1000) NOT NULL,
        edited_at_utc timestamp with time zone,
        moderation_status character varying(20) NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_comments" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223112711_AddComments') THEN
    CREATE INDEX ix_comments_ascent ON comments (ascent_id, created_at_utc, id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223112711_AddComments') THEN
    CREATE INDEX ix_comments_author ON comments (author_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223112711_AddComments') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261223112711_AddComments', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE EXTENSION IF NOT EXISTS unaccent;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE OR REPLACE FUNCTION immutable_unaccent(text)
    RETURNS text
    LANGUAGE sql IMMUTABLE PARALLEL SAFE STRICT
    AS $$ SELECT unaccent('unaccent', $1) $$;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE TABLE clubs (
        id uuid NOT NULL,
        name character varying(60) NOT NULL,
        slug character varying(80) NOT NULL,
        description character varying(500),
        visibility character varying(20) NOT NULL,
        join_policy character varying(20) NOT NULL,
        created_by_user_id uuid NOT NULL,
        moderation_status character varying(20) NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_clubs" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE TABLE club_memberships (
        id uuid NOT NULL,
        club_id uuid NOT NULL,
        user_id uuid NOT NULL,
        role character varying(20) NOT NULL,
        status character varying(20) NOT NULL,
        joined_at_utc timestamp with time zone,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_club_memberships" PRIMARY KEY (id),
        CONSTRAINT "FK_club_memberships_clubs_club_id" FOREIGN KEY (club_id) REFERENCES clubs (id) ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE INDEX ix_club_memberships_user ON club_memberships (user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE UNIQUE INDEX ux_club_memberships_owner ON club_memberships (club_id) WHERE role = 'Owner';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE UNIQUE INDEX ux_club_memberships_pair ON club_memberships (club_id, user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE INDEX ix_clubs_created_by ON clubs (created_by_user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE UNIQUE INDEX ux_clubs_slug ON clubs (slug);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    CREATE UNIQUE INDEX ux_clubs_folded_name ON clubs (lower(immutable_unaccent(name)));
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223150905_AddClubs') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261223150905_AddClubs', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223171553_DeferClubOwnerUniqueness') THEN
    DROP INDEX ux_club_memberships_owner;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223171553_DeferClubOwnerUniqueness') THEN
    ALTER TABLE club_memberships
    ADD CONSTRAINT ux_club_memberships_owner
    EXCLUDE USING btree (club_id WITH =) WHERE (role = 'Owner')
    DEFERRABLE INITIALLY DEFERRED;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223171553_DeferClubOwnerUniqueness') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261223171553_DeferClubOwnerUniqueness', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223213414_AddClubAvatar') THEN
    ALTER TABLE clubs ADD avatar_public_id character varying(255);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261223213414_AddClubAvatar') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261223213414_AddClubAvatar', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224103138_AddNotificationIndexes') THEN
    CREATE INDEX ix_notifications_actor ON notifications (actor_id) WHERE actor_id IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224103138_AddNotificationIndexes') THEN
    CREATE INDEX ix_notifications_unread ON notifications (recipient_id) WHERE read_at_utc IS NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224103138_AddNotificationIndexes') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261224103138_AddNotificationIndexes', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224123907_AddFeedAscentUserPeakIndex') THEN
    CREATE INDEX ix_feed_ascents_user_peak ON feed_ascents (user_id, peak_id) WHERE NOT is_deleted AND moderation_status = 'Visible' AND visibility <> 'Private';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224123907_AddFeedAscentUserPeakIndex') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261224123907_AddFeedAscentUserPeakIndex', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    ALTER TABLE profile_directory ADD country_code character(2);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE TABLE suggestion_dismissals (
        id uuid NOT NULL,
        user_id uuid NOT NULL,
        dismissed_user_id uuid NOT NULL,
        dismissed_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_suggestion_dismissals" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE TABLE suggestion_opt_outs (
        user_id uuid NOT NULL,
        opted_out_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_suggestion_opt_outs" PRIMARY KEY (user_id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE INDEX ix_profile_directory_country ON profile_directory (country_code) WHERE country_code IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE INDEX ix_feed_ascents_peak_public_date ON feed_ascents (peak_id, ascent_date DESC) INCLUDE (user_id) WHERE NOT is_deleted AND moderation_status = 'Visible' AND visibility = 'Public';
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE INDEX ix_feed_ascents_user_date ON feed_ascents (user_id, ascent_date DESC) INCLUDE (peak_id) WHERE NOT is_deleted;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE INDEX ix_suggestion_dismissals_dismissed ON suggestion_dismissals (dismissed_user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    CREATE UNIQUE INDEX ux_suggestion_dismissals_pair ON suggestion_dismissals (user_id, dismissed_user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261224145817_AddFollowSuggestions') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261224145817_AddFollowSuggestions', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225001004_AddFeedAscentCompanions') THEN
    CREATE TABLE feed_ascent_companions (
        ascent_id uuid NOT NULL,
        user_id uuid NOT NULL,
        CONSTRAINT "PK_feed_ascent_companions" PRIMARY KEY (ascent_id, user_id),
        CONSTRAINT "FK_feed_ascent_companions_feed_ascents_ascent_id" FOREIGN KEY (ascent_id) REFERENCES feed_ascents (ascent_id) ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225001004_AddFeedAscentCompanions') THEN
    CREATE INDEX ix_feed_ascent_companions_user ON feed_ascent_companions (user_id, ascent_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225001004_AddFeedAscentCompanions') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261225001004_AddFeedAscentCompanions', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE TABLE challenges (
        id uuid NOT NULL,
        year integer NOT NULL,
        month integer NOT NULL,
        starts_on date NOT NULL,
        ends_on date NOT NULL,
        kind character varying(30) NOT NULL,
        target integer NOT NULL,
        min_altitude_m integer,
        status character varying(20) NOT NULL,
        published_by uuid NOT NULL,
        published_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_challenges" PRIMARY KEY (id),
        CONSTRAINT ck_challenges_month CHECK (month BETWEEN 1 AND 12),
        CONSTRAINT ck_challenges_target CHECK (target BETWEEN 1 AND 100)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE TABLE challenge_badges (
        id uuid NOT NULL,
        challenge_id uuid NOT NULL,
        user_id uuid NOT NULL,
        earned_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_challenge_badges" PRIMARY KEY (id),
        CONSTRAINT "FK_challenge_badges_challenges_challenge_id" FOREIGN KEY (challenge_id) REFERENCES challenges (id) ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE TABLE challenge_participants (
        id uuid NOT NULL,
        challenge_id uuid NOT NULL,
        user_id uuid NOT NULL,
        joined_on date NOT NULL,
        joined_at_utc timestamp with time zone NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_challenge_participants" PRIMARY KEY (id),
        CONSTRAINT "FK_challenge_participants_challenges_challenge_id" FOREIGN KEY (challenge_id) REFERENCES challenges (id) ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE INDEX ix_challenge_badges_user ON challenge_badges (user_id, earned_at_utc DESC);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE UNIQUE INDEX ux_challenge_badges_pair ON challenge_badges (challenge_id, user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE INDEX ix_challenge_participants_user ON challenge_participants (user_id, challenge_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE UNIQUE INDEX ux_challenge_participants_pair ON challenge_participants (challenge_id, user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE INDEX ix_challenges_month ON challenges (year, month);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    CREATE INDEX ix_challenges_starts_on ON challenges (starts_on);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225115747_AddChallenges') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261225115747_AddChallenges', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225163249_AddClubRanking') THEN
    ALTER TABLE club_memberships ADD show_in_ranking boolean NOT NULL DEFAULT TRUE;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225163249_AddClubRanking') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261225163249_AddClubRanking', '10.0.10');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225214305_AddPushDevices') THEN
    ALTER TABLE profile_directory ADD display_name character varying(60);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225214305_AddPushDevices') THEN
    CREATE TABLE push_devices (
        id uuid NOT NULL,
        installation_id uuid NOT NULL,
        user_id uuid NOT NULL,
        token character varying(1024) NOT NULL,
        platform character varying(20) NOT NULL,
        locale character varying(10) NOT NULL,
        created_at_utc timestamp with time zone NOT NULL,
        updated_at_utc timestamp with time zone NOT NULL,
        CONSTRAINT "PK_push_devices" PRIMARY KEY (id)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225214305_AddPushDevices') THEN
    CREATE INDEX ix_push_devices_user ON push_devices (user_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225214305_AddPushDevices') THEN
    CREATE UNIQUE INDEX ux_push_devices_installation ON push_devices (installation_id);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225214305_AddPushDevices') THEN
    CREATE UNIQUE INDEX ux_push_devices_token ON push_devices (token);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261225214305_AddPushDevices') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261225214305_AddPushDevices', '10.0.10');
    END IF;
END $EF$;
COMMIT;

