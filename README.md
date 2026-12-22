# social-service-database

SQL versionado de `peaker_social` (PostgreSQL 16), la base de datos de `social-service`.

## Qué hay aquí

```
schema/
└── 00.0001.0000/001-initial-schema.sql
```

Todos generados, idempotentes y **acumulativos** (`DEVELOPMENT.md` §8). Qué aporta cada versión:

| Versión | Contenido |
|---|---|
| `00.0001.0000` | Andamiaje (P1): `deleted_users` (fila lápida de `UserDeleted`), `outbox_messages` con `ix_outbox_messages_processed_at_utc` y `processed_messages` |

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
