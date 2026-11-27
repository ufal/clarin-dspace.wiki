> 📝 **Draft.** Describes the CLARIN OIDC login from the draft PR [#1444](https://github.com/ufal/clarin-dspace/pull/1444) (on top of #1433). It's not in a release yet.

# Overview

The CLARIN OIDC plugin (`org.dspace.authenticate.clarin.ClarinOidcAuthentication`) logs users in through an OpenID Connect provider, such as e-INFRA CZ / CESNET (`https://login.e-infra.cz/oidc/`). It runs on Spring Security's `oauth2Login()`. Spring handles discovery, state, nonce, PKCE, the code exchange and the ID token and UserInfo validation. The plugin decides **which account** the verified login belongs to.

How it differs from the stock DSpace `OidcAuthentication`:

| | stock `OidcAuthentication` | CLARIN `ClarinOidcAuthentication` |
|---|---|---|
| user identified by | email | the ID token's `sub` with the provider (table `authentication_identity`) |
| existing account found by email | always linked | refused by default (`authentication-oidc.email-fallback`) |
| link to a Shibboleth account | – | by the provider's external IDs (`authentication-oidc.user-info.external-ids`) |
| provider endpoints | configured one by one | OIDC discovery from `authentication-oidc.issuer` |
| state / nonce / PKCE | – | yes, kept in an HTTP session |
| groups | – | claim → group mapping, default group |
| CLARIN user registration | – | created, with the organization `oidc:<iss>` |

All settings are in `dspace/config/modules/authentication-oidc.cfg`. The "CLARIN extension" section there documents every key. Set yours in `local.cfg`.

# Enabling

1. **Enable the plugin** in `local.cfg` *instead of* the stock `OidcAuthentication`, next to the plugins you keep:
   ```
   plugin.sequence.org.dspace.authenticate.AuthenticationMethod = org.dspace.authenticate.clarin.ClarinOidcAuthentication
   ```
   **Restart** after changing the plugin sequence. The login endpoints only exist when the plugin was in the sequence at startup.

2. **Register a client at the provider** (a confidential client):
   - **Redirect URI**: `${dspace.server.url}/api/authn/oidc-callback`, e.g. `https://lindat.mff.cuni.cz/repository/server/api/authn/oidc-callback`. `authentication-oidc.redirect-url` is used by the stock plugin only.
   - **Scopes**: `openid`, plus whatever your claims need (see below).
   - **Client authentication**: `client_secret_post` (default) or `client_secret_basic`.
   - **ID tokens** must be signed with **RS256**. Other algorithms are rejected.

3. **Configure**:
   ```
   authentication-oidc.issuer = https://login.e-infra.cz/oidc/
   authentication-oidc.client-id = ...
   authentication-oidc.client-secret = ...
   authentication-oidc.scopes = openid,email,profile,eduperson_entitlement,voperson_external_affiliation,voperson_external_id
   ```
   The issuer must be **exactly** the `issuer` value of `<issuer>/.well-known/openid-configuration`. Mind the trailing slash.

4. **Database**: the `authentication_identity` table is created by the Flyway migration on startup.

The UI's login menu shows the OIDC option, which points to `${dspace.server.url}/api/authn/oidc/start/clarin-oidc?redirectUrl=...`. After the login, the browser returns to `redirectUrl`. Only URLs on `dspace.ui.url`, `dspace.server.url` or `rest.cors.allowed-origins` are accepted (exact scheme, host and port); anything else goes to `dspace.ui.url`.

# Configuration reference

Every key is `authentication-oidc.<key>`. Where both exist, a claim is read from UserInfo first, then from the ID token.

### Provider

| key | default | |
|---|---|---|
| `issuer` | – | required; endpoints come from discovery, and the `*-endpoint` keys aren't used |
| `client-id`, `client-secret` | – | required |
| `scopes` | `openid,email,profile` | `openid` is always added |
| `token-endpoint-auth-method` | `client_secret_post` | or `client_secret_basic` |
| `provider` | the ID token's `iss` | label stored with each identity; see [Changing the issuer](#changing-the-issuer) |

### Claims

| key | default | |
|---|---|---|
| `user-info.email` | `email` | |
| `user-info.email-verified` | `email_verified` | |
| `user-info.first-name` / `user-info.last-name` | `given_name` / `family_name` | used when an account is registered |
| `user-info.organization` | `iss` | see [Organization](#organization) |
| `user-info.external-ids` | not set | see [Linking to Shibboleth accounts](#linking-to-shibboleth-accounts) |
| `can-self-register` | `true` | `false`: a login with no account to log into fails |

### Email verification and email fallback

| key | default | |
|---|---|---|
| `email-fallback` | `false` | link a login to an existing account found **only by its email** |
| `require-verified-email` | `${authentication-oidc.email-fallback}` | refuse a login whose email the provider doesn't mark as verified |

**`email-fallback`** works like `authentication-shibboleth.email-fallback`. When it's off, a login whose email belongs to an existing account is refused, and the user goes to the UI's duplicate-user page. Even when it's on, an account with a netid (a Shibboleth account) or an administrator account is never linked by email.

**`require-verified-email`** follows `email-fallback`, so it's off by default and turns on with it.
- **Missing claim:** a missing `email_verified` counts as not verified.
- **Every login:** when on, it applies to every login that carries an email, not only to linking. A provider that doesn't send `email_verified` (CESNET's doesn't) then has *every* such login refused.
- **Existing users too:** the check comes before the account lookup, so it also refuses a user who already has an account, e.g. after they changed their email at the provider. They can log in again once the provider has verified the new address. A user whose email was never verified is never registered or linked in the first place.
- **When it's off:** with `email-fallback` off, an unverified email can at most register a new account, or rename the login's own account, under someone else's address.

> ⚠️ **`email-fallback = true` together with an explicit `require-verified-email = false`** links a login to an existing account found by an email the provider never verified. Anyone who can set that email at the provider can take over the account. It's allowed on purpose, for providers without `email_verified`. Only use it if you trust the provider's emails.

### Linking to Shibboleth accounts

`user-info.external-ids` names a claim listing the eduPersonPrincipalNames of the user's other, verified identities. For e-INFRA CZ that's `voperson_external_id` (request the scope of the same name). A user's identity only appears there after they've logged in with it at e-INFRA.

On the **first** OIDC login, the account whose Shibboleth netid (`<eppn>[<IdP entityID>]`) has one of these values is linked:
- **No match, or more than one:** the login continues as if the key weren't set.
- **An administrator account:** the login is refused as a duplicate user.
- **Which IdP:** the `[IdP]` part of the netid isn't compared. Only set this for a provider that verifies these identities.

The linked account keeps its netid and its Shibboleth login.

### Organization

When an account gets its CLARIN user registration, the organization is the first value of `user-info.organization`, prefixed with **`oidc:`**, e.g. `oidc:https://login.e-infra.cz/oidc/`. That happens when the account is registered, or linked while it has no registration yet. Without a value it's `Unknown`.
- **Never updated:** as with Shibboleth, the organization isn't changed on later logins, and an existing registration (e.g. a Shibboleth account's) keeps its organization.
- **Why the prefix:** it keeps the value from ever equalling a SAML IdP entityID. Otherwise a Shibboleth login through that IdP could take over the account by email.

### Groups

The rules use the same syntax as `authentication-shibboleth.header.<attribute>`. Each `claim.<claim>` is a comma-separated list of `VALUE => GROUP` rules, matched against ID token or UserInfo claims (a string, or each value of a JSON array):
```
authentication-oidc.claim.eduperson_entitlement = urn:geant:cesnet.cz:group:einfra => eInfra Users
authentication-oidc.claim.voperson_external_affiliation = staff@* => Staff, member@cuni.cz => CUNI Members, *@mff.cuni.cz => MFF
```
- **Groups:** a GROUP is the exact name of an existing DSpace group. To put users into several groups, repeat the VALUE. Escape a comma as `\,`.
- **Exact match:** VALUE is matched exactly, except:
  - `role@*` matches the role with any scope, and `*@scope` matches any role with that scope. The whole scope must match, not a suffix of it.
  - mind that e-INFRA also passes on non-academic identities, e.g. `affiliate@google.extidp.cesnet.cz`, so `affiliate@*` includes Google accounts.
  - the authority of an AARC entitlement URN (from `#` on) is ignored on both sides (AARC-G069). Role and subgroup URNs (`:role=…`, `:subgroup`) are different values.
- **Default group:** `default.auth.group` is a group every OIDC user is placed into. It's set in `clarin-dspace.cfg` (`Authenticated`), next to the Shibboleth one.

These are *special groups*, resolved at login only (see [Limitations](#known-limitations)).

# How a login is resolved

After Spring has verified the login, the plugin runs these steps:

1. **Email check.** If the login carries an email, `require-verified-email` is on and the email isn't verified, the login is refused, even for a user who already has an account.
2. **Known identity.** The account linked to (`provider`, `sub`) is logged in.
3. **External ID.** The one account whose netid matches an external ID is linked (see above).
4. **Email.** The login has no email: it fails. The email belongs to an account: the login is linked if `email-fallback` allows it, otherwise refused as a duplicate user.
5. **Register.** A new account is created: email, names, `can_log_in = false` (no password login), its identity, and a registration with the organization. With `can-self-register = false`, the login fails instead.

**Updates on each login.** On a login that links an account and on every later login, the same steps run when the login carries an email:
- **Email:** the account's email (and its registration emails) is set to the provider's email. If another account already uses that email, it stays unchanged, with a warning in the log. Each change is logged at INFO with the EPerson id and the old and new email.
- **Registration:** a registration is created if the account has none.
- **Not touched:** names, the organization of an existing registration, the netid and `can_log_in`. A linked account keeps its password login, as with Shibboleth.

If the IdP and the OIDC provider send different emails for one person, each login sets its own email.

An identity is removed with its EPerson (`ON DELETE CASCADE`). To unlink one by hand, delete its row in `authentication_identity`.

# Failure handling

| situation | the browser goes to |
|---|---|
| email belongs to an account that may not be linked; account already linked to another identity of this provider; external ID matches an administrator | `<dspace.ui.url>/login/duplicate-user?email=<the login's email>` |
| anything else: no email, unverified email, self-registration off, invalid state/code/token, provider error, the user cancelled | `<dspace.ui.url>/login?error=shibboleth-authentication-failed` |

The reason is in the backend log.

# Operations

- **Sticky sessions.** The pending login (state, nonce, PKCE verifier, `redirectUrl`) lives in an HTTP session (`JSESSIONID`) from the start of the login to the redirect back from the provider. The session is then invalidated. With more than one backend replica, the load balancer must route both requests to the same replica.
- **Restart for provider changes.** Discovery runs at the first login. If the provider is unreachable, that login start answers 500, and the next one retries. Changes to `issuer`, `client-id`, `client-secret`, `scopes` or `token-endpoint-auth-method` need a restart.
- **Timeouts.** The calls to the provider (discovery, JWKS, token, UserInfo) only use the JVM-wide `-Dsun.net.client.defaultConnectTimeout` / `-Dsun.net.client.defaultReadTimeout`. Our `Dockerfile` sets them in `CATALINA_OPTS` (10 s / 60 s). If you set your own `CATALINA_OPTS`, keep them. Otherwise a provider that accepts connections but never answers blocks login requests indefinitely.

### Changing the issuer
Identities are stored under the `provider` label, which defaults to the issuer. If the same provider gets a new issuer URL, set `authentication-oidc.provider` to the **old** issuer value. Otherwise existing users aren't found by their identities anymore.

# Known limitations

- **No email entry.** There's no form for a login without an email (unlike Shibboleth's email verification flow). Such a first login fails.
- **Shibboleth-worded failures.** The generic failure page reuses the Shibboleth message (`shibboleth-authentication-failed`).
- **One provider.** There's no logout at the provider and no token refresh.
- **Groups resolved at login.** Groups come from the claims at login and travel in the DSpace JWT. Changes at the provider take effect at the next login.
- **One pending login per browser.** Starting a second login in another tab replaces the first, so the first tab's return fails. Log in again.
