# Remark42

| Setting                    | Production value             |
| -------------------------- | ---------------------------- |
| Astro canonical site       | `https://blog.022518.xyz/`    |
| Remark42 public URL        | `https://comments.022518.xyz` |
| Cloudflare Tunnel origin   | `http://127.0.0.1:18042`      |
| Remark42 site ID            | `hughsonnet`                 |
| VPS                        | `par`                        |

The GitHub Pages workflow sets `REMARK42_HOST` and `REMARK42_SITE_ID` for
production builds. The Pages custom domain is managed in repository settings.
Set both build variables to a dedicated test backend and site ID for local
integration. Astro omits the widget when either variable is absent.

Posts have comments enabled by default. Add `comments: false` to a post's
frontmatter to hide its widget. The thread key is the post's canonical URL,
including its trailing slash. A `canonicalURL` frontmatter override also changes
the thread key. Remark42 provides a
[URL migration procedure](https://remark42.com/docs/backup/url-migration/) for a
future domain or permalink change.

## Alpine Linux installation

Run the following from the root console on `par`. The installer verifies the
[official v1.19.0 x86_64 archive](https://github.com/umputun/remark42/releases/tag/v1.19.0),
creates a dedicated service account, generates signing and moderation
credentials in the root-only configuration, and registers the OpenRC service
in the default runlevel after the local health check succeeds.

```sh
(
    set -eu
    remark42_staging=/home/french/remark42-install.QRbFSMIz
    remark42_work=$(mktemp -d /root/remark42-install.XXXXXXXX)
    for name in install-alpine.sh remark42.initd remark42.confd.example; do
        install -m 0600 "$remark42_staging/$name" "$remark42_work/$name"
    done
    cd "$remark42_work"
    sh ./install-alpine.sh
    rc-service remark42 status
)
```

The existing token-managed Cloudflare Tunnel publishes
`comments.022518.xyz` to the loopback origin. Remark42 uses the HTTPS public
URL for widget and authentication links. It trusts the immediate Tunnel peer
at `127.0.0.1/32` to use Cloudflare's forwarded visitor address. Cloudflare
strips inbound `X-Real-IP` and appends the visitor address to `X-Forwarded-For`.
[Cloudflare request headers](https://developers.cloudflare.com/fundamentals/reference/http-headers/).

The blog and comment widget are separate origins on the same HTTPS site.
`ALLOWED_HOSTS` permits the blog to embed the widget. The configuration uses
Remark42's default cookie behavior and leaves JWT response headers disabled.
After installation, verify public `/ping`, the widget and same-site sign-in.

Anonymous comments are held for approval. The configuration's `ADMIN_PASSWD`
allows an operator to list and approve pending comments through the Remark42
API at the private listener. Use `curl -u admin` to enter the password at the
prompt. [Premoderation guide](https://remark42.com/docs/configuration/premoderation/) ·
[API reference](https://remark42.com/docs/contributing/api/).

## Operations and backups

- Check `rc-service remark42 status`, `rc-update show default`, the
  `remark42` tag in syslog, and `curl -fsS http://127.0.0.1:18042/ping`.
- Remark42 makes daily compressed backups in `/var/lib/remark42/backup`
  and keeps 14 per site. Check their age and run `gzip -t` on a backup file.
- Copy the logical backups and the `avatars` and `pictures` directories to
  off-host backup storage. Keep `/etc/conf.d/remark42` in encrypted,
  access-controlled backup storage. It contains the signing secret and any
  authentication credentials. Test
  [restores](https://remark42.com/docs/backup/restore/) in an isolated instance.
- To upgrade, verify the replacement official archive and keep a copy of the
  current executable and a fresh backup. Stop only `remark42`, replace the
  executable, then start it and verify HTTP, authentication and persisted
  comments. Check release notes for database compatibility before rolling
  back the executable.

## Historical comments

The previous widget used the GitHub Discussions Announcements category. One
[legacy thread](https://github.com/hughsonnet/hughsonnet.github.io/discussions/1)
for the first post was found with a reply. It remains available at that link.
Remark42's [built-in migration tools](https://remark42.com/docs/backup/migration/)
do not list GitHub Discussions. An import would require an export and an
explicit mapping of author attribution, reply hierarchy and thread URLs.

The frontend uses the official
[Remark42 Astro integration](https://remark42.com/docs/manuals/integration-with-astro/)
and [single-page application API](https://remark42.com/docs/configuration/frontend/spa/).
