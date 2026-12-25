# social-service-database

SQL versionado de `peaker_social` (PostgreSQL 16), la base de datos de `social-service`.

## Qué hay aquí

```
schema/
├── 00.0001.0000/001-initial-schema.sql
├── 00.0002.0000/001-add-follows-and-profile-directory.sql
├── 00.0003.0000/001-add-blocks.sql
├── 00.0004.0000/001-add-feed-ascents.sql
├── 00.0005.0000/001-add-kudos.sql
├── 00.0006.0000/001-add-moderation.sql
├── 00.0007.0000/001-add-comments.sql
├── 00.0008.0000/001-add-clubs.sql
├── 00.0009.0000/001-defer-club-owner-uniqueness.sql
├── 00.0010.0000/001-add-club-avatar.sql
├── 00.0011.0000/001-add-notification-indexes.sql
├── 00.0012.0000/001-add-feed-ascent-user-peak-index.sql
├── 00.0013.0000/001-add-follow-suggestions.sql
├── 00.0014.0000/001-add-feed-ascent-companions.sql
├── 00.0015.0000/001-add-challenges.sql
├── 00.0016.0000/001-add-club-ranking.sql
└── 00.0017.0000/001-add-push-devices.sql
```

Todos generados, idempotentes y **acumulativos** (`DEVELOPMENT.md` §8). Qué aporta cada versión:

| Versión | Contenido |
|---|---|
| `00.0001.0000` | Andamiaje (P1): `deleted_users` (fila lápida de `UserDeleted`), `outbox_messages` con `ix_outbox_messages_processed_at_utc` y `processed_messages` |
| `00.0002.0000` | Seguir (P2a): `profile_directory` (copia de la visibilidad de cada perfil) y `follows`, con `ck_follows_not_self`, `ux_follows_pair` y los índices parciales de aceptados y pendientes |
| `00.0003.0000` | Bloqueo (P2b): `blocks`, con `ck_blocks_not_self`, `ux_blocks_pair` y `ix_blocks_blocked` |
| `00.0004.0000` | Feed (P4): `feed_ascents`, copia de las ascensiones con lápida (`is_deleted`) y `last_event_at_utc`, y los índices `ix_feed_ascents_user_registered` (parcial, para la consulta del feed), `ix_feed_ascents_public_peak` e `ix_feed_ascents_peak` |
| `00.0005.0000` | Kudos (P5): `kudos`, uno por montañero y ascensión con `ux_kudos_pair`, e `ix_kudos_user` para la baja |
| `00.0006.0000` | Moderación (P6): `reports` (denuncias y avisos, con `ux_reports_reporter_target` parcial para una denuncia por denunciante y contenido), `moderation_actions` (traza solo de inserción: los triggers `tr_moderation_actions_immutable` y `tr_moderation_actions_no_truncate` rechazan `UPDATE`, `DELETE` y `TRUNCATE`), `notifications` (bandeja, con `payload` `jsonb`) y `profile_directory.moderation_status` |
| `00.0007.0000` | Comentarios (P7): `comments`, con `moderation_status` para ocultarlos, `ix_comments_ascent (ascent_id, created_at_utc, id)` para el hilo en orden ascendente e `ix_comments_author` para la baja y el tope de 10 por minuto |
| `00.0008.0000` | Clubes (P8a): extensión `unaccent` y función `immutable_unaccent`, `clubs` (con `ux_clubs_slug` y `ux_clubs_folded_name` sobre `lower(immutable_unaccent(name))` para el nombre único sin mayúsculas ni acentos) y `club_memberships` (FK en cascada, `ux_club_memberships_pair` y `ux_club_memberships_owner` parcial: un solo owner por club) |
| `00.0009.0000` | Membresías (P8a): sustituye el índice parcial `ux_club_memberships_owner` por una restricción de exclusión con el mismo nombre, `DEFERRABLE INITIALLY DEFERRED`, para que transferir la propiedad (bajar al owner y subir al sucesor) se compruebe al confirmar |
| `00.0010.0000` | Avatar de club (P8a): `clubs.avatar_public_id`, el identificador del recurso `authenticated` de Cloudinary |
| `00.0011.0000` | Notificaciones (P9): `ix_notifications_unread` (parcial sobre `recipient_id` con `read_at_utc IS NULL`, para el contador de no leídas) e `ix_notifications_actor` (parcial sobre `actor_id`, para borrar en la baja las que provocó el usuario). Sin columnas nuevas: los tipos nuevos caben en `type` y `subject_type` |
| `00.0012.0000` | Quién de los que sigo ha subido este pico (P10): `ix_feed_ascents_user_peak`, parcial sobre `(user_id, peak_id)` con las ascensiones no borradas, visibles y no `Private`. La consulta parte de los seguidos y busca sus ascensiones en el pico; sin él, en un pico con decenas de miles de ascensiones recorría todas (263 ms frente a 22 ms medidos) |
| `00.0013.0000` | Sugerencias de a quién seguir (P11): `profile_directory.country_code` (país del perfil, con `ix_profile_directory_country` parcial), `suggestion_dismissals` (descartes, `ux_suggestion_dismissals_pair` e `ix_suggestion_dismissals_dismissed` para la baja), `suggestion_opt_outs` (quien no quiere que le sugieran) y dos índices de `feed_ascents` para la puntuación: `ix_feed_ascents_peak_public_date` (`peak_id, ascent_date DESC` incluyendo `user_id`, parcial `Public`), que sirve las 1.000 ascensiones públicas más recientes de cada pico, e `ix_feed_ascents_user_date` (`user_id, ascent_date DESC` incluyendo `peak_id`, sin las borradas), que sirve los picos más recientes del usuario |
| `00.0014.0000` | Etiquetas de compañeros (P12): `feed_ascent_companions` (`ascent_id`, `user_id`; clave compuesta y borrado en cascada desde `feed_ascents`) con `ix_feed_ascent_companions_user` (`user_id, ascent_id`). La rama del feed que trae las ascensiones en las que sale alguien a quien sigues parte de ese índice y busca cada ascensión por su clave, así que su coste depende de las etiquetas de la gente seguida y no del tamaño de `feed_ascents` |
| `00.0015.0000` | Retos mensuales e insignias (P13): `challenges` (mes, tipo, objetivo, altitud mínima y estado, con `ix_challenges_month` para el tope de 10 por mes y `ix_challenges_starts_on` para los retos del mes), `challenge_participants` (único por reto y usuario, `ix_challenge_participants_user` para evaluar insignias y para la baja) y `challenge_badges` (único por reto y usuario, `ix_challenge_badges_user` para las insignias del perfil). El progreso no se guarda: se calcula sobre `feed_ascents` |
| `00.0016.0000` | Ranking del club (P14): `club_memberships.show_in_ranking` (`boolean NOT NULL DEFAULT true`), el interruptor «Aparecer en el ranking» de cada miembro. El ranking no se guarda: se calcula al vuelo sobre `feed_ascents`, sin índice nuevo (medido con 500 miembros y 20 000 ascensiones) |
| `00.0017.0000` | Notificaciones push en la app (P15 · B16): `push_devices` (instalación y token únicos, `ix_push_devices_user` para enviar y para la baja; token de hasta 1024 caracteres, por el límite del índice único B-tree) y `profile_directory.display_name`, el nombre visible para el texto de las push, que llega en `ProfileUpdated` |

## Cómo se genera

**Este repositorio no se escribe a mano.** La fuente de verdad son las migraciones EF Core de
`social-service/SocialService/SocialService.Infrastructure/Persistence/Migrations/`. Tras crear una
migración nueva:

```bash
cd social-service/SocialService

dotnet ef migrations add <NombreDeLaMigracion> \
  --project SocialService.Infrastructure \
  --startup-project SocialService.API \
  --output-dir Persistence/Migrations

dotnet ef migrations script --idempotent \
  --project SocialService.Infrastructure \
  --startup-project SocialService.API \
  --output ../../social-service-database/schema/<version>/<n>-<nombre>.sql
```

Un script publicado **no se edita nunca**: se corrige con una migración nueva.

## Cómo se aplica

En Docker, el contenedor efímero `social-migrator` (stage `migrator` del `Dockerfile`) ejecuta un
bundle EF autocontenido antes de que arranque el servicio. Estos scripts son el artefacto de
publicación del esquema; **no** se montan en el contenedor de base de datos.

Fuera de Docker:

```bash
dotnet ef database update \
  --project SocialService.Infrastructure \
  --startup-project SocialService.API
```

Detalle en `.claude/docs/DEVELOPMENT.md` §8 y esquema en `.claude/docs/DESIGN.md` §7bis.
