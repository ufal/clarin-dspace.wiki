# CLARIN-DSpace

CLARIN-DSpace is a repository platform built on [DSpace 7](https://wiki.lyrasis.org/display/DSDOC7x/) with extensions for the [CLARIN](https://www.clarin.eu/) research infrastructure — persistent identifiers, Shibboleth AAI, a licensing framework, featured services (WebLicht, citations), and more.

**Current version:** see [Release Notes](ReleaseNotes)

---

## Quick links

| | |
|---|---|
| 🚀 **[Installation](NewInstallation)** | Docker-based setup for backend, frontend, Solr, and DB |
| 📦 **[Docker Tags](Docker-Tags)** | Image tagging strategy and CI/CD pipeline |
| ☸️ **[Kubernetes Deployment](Kubernetes-deployment)** | Production K8s configuration |
| 📖 **[User Guide](For-users)** | Uploading files, handles, tombstones, featured services |
| 🔧 **[Developer Guide](Developing-backend)** · [Frontend](Developing-frontend) | Backend & frontend development |
| 🧪 **[Testing](Testing)** · [CLI Commands](CLI-commands) | Test strategies and command reference |

---

## Key features

- **[CLARIN Licenses](Clarin-Licenses)** — custom license framework with download-time agreement dialog
- **[PIDs, Handles & DOIs](PIDs-Persistent-Identifiers)** — per-community prefixes, EPIC API, external handles, DataCite DOI minting

TODO: should the file be in new/?

- **[Submission Workflow](Features#submission-workflow)** — complex fields, autocomplete, CMDI upload, sharing/changing submitter, admin-only fields
- **[Shibboleth AAI](Shibboleth)** · **[DiscoJuice](Discojuice-set-up)** — federated authentication with auto-registration
- **[Featured Services / Refbox](Refbox-services-integration)** — citations and linked external services on item pages
- **[S3 Storage](S3-Storage-Integration)** · **[Matomo Analytics](Start-Matomo)** · **[Health Report](health-report)** — operations & monitoring

👉 **[Full feature list →](Features)**

---

## Operations

[Samples (.env, Nginx)](Samples) · [Nginx + Shibboleth](Using-Nginx) · [Handle Server](Handle-Server) · [S3 Storage](S3-Storage-Integration) · [Matomo](Start-Matomo) · [Google Analytics](Google-Analytics) · [Solr](Solr) · [Logging](Logging) · [Health Report](health-report) · [Deploy Checks](Internal-Deploy-Checks)

---

## Reference & checklists

[Repository Checklist](Repository-Checklist) 📝 · [Troubleshooting](Problems-errors) · [Metadata Info](Metadata-info) 📝 · [Authorizations](Authorizations) 📝 · [Search, Browse & Filters](Search,-browse-&-filters) 📝 · [FAQ](FAQ)

📝 = page needs a v7 update — content is conceptually valid but may reference v5 specifics.

---

<details><summary>Looking for the old v5 wiki?</summary>

The previous DSpace v5–based documentation is preserved in the [Old Home (v5)](OldHome) page. Those pages are marked with ⚠️ banners. See also: [Migration to DSpace 7.2.1](Migration-to-DSpace7.2.1.)

</details>
