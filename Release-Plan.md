# **DRAFT** CLARIN-DSpace Release Plan

CLARIN-DSpace is a fork of DSpace that provides an opinionated configuration and [new features](Features). This page documents our fork's support strategy and release management approach to help set clear expectations for all stakeholders.



## Upstream DSpace Release Context

DSpace follows an annual major release cycle (typically in June) and [provides security support](https://wiki.lyrasis.org/spaces/DSPACE/pages/34655626/DSpace+Software+Support+Policy) for three consecutive major versions. Although bug fixes are primarily provided for the most recent major version, they are frequently backported to older supported versions as well.

```mermaid
---
config:
  theme: 'default'
---

gantt
    title Upstream DSpace Support Windows
    dateFormat YYYY-MM
    axisFormat %Y
    tickInterval 12month
    
    section Upstream Versions
    DSpace 5  :done, d5, 2015-01, 2023-01
    DSpace 6  :done, d6, 2016-10, 2023-07
    DSpace 7 feature complete :vert, fcd7, 2023-06, 1d
    DSpace 7  :active, d7, 2021-08-02, until d10
    DSpace 8  :active, d8, 2024-06-21, until md11
    DSpace 9  :active, d9, 2025-05-23, until md12
    DSpace 10 (TBA) :crit, d10, 2026-06, until md13

    %%D10 (TBA) :vert, md10, 2026-06, 1d
    D11 (TBD) :vert, md11, 2027-06, 1d
    D12 (TBD) :vert, md12, 2028-06, 1d
    D13 (TBD) :vert, md13, 2029-06, 1d

    D7 Angular 15 EOL :milestone, a15, 2024-05-18, 1d
    D8 Angular 17 EOL :milestone, a17, 2025-05-15, 1d
    D9/10 Angular 20 EOL :milestone, a20, 2026-11-28, 1d

    D7 Spring Boot 2.7 EOL :milestone, sb27, 2023-06-30, 1d
    D7 Spring Framework 5.3 EOL :milestone, sf53, 2024-08-31, 1d
    D7 Hibernate 5.6 EOL :milestone, h56, 2023-02-06, 1d

    D8/9/10 Spring Boot 3.5 EOL :milestone, sb35, 2026-06-30, 1d
    D8/9/10 Spring Framework 6.2 EOL :milestone, sf62, 2026-06-30, 1d
    D8/9/10 Hibernate 6.4 EOL :milestone, h64, 2024-08-06, 1d
 
    
    section CLARIN-DSpace Releases
    CLARIN-DSpace @v5 -> @v7 codebase update :done, migration, 2021-10, until c7
    CLARIN-DSpace@v7 :active, c7, 2025-06, until c9
    Expected CLARIN-DSpace@v9.x release :milestone, c9, 2026-10, 1d
```

The EOL dates for dependencies mark the end of public/open-source/security support. Commercial support may be available beyond these dates. For Hibernate ORM versions prior to 7.0, the actual "stable support" end dates are unspecified; therefore, the dates shown in the chart represent the release dates of the last patch version.

## Release Strategy

Our strategy is to base each release on a supported upstream DSpace version. The choice of upstream version depends on our assessment of stability and the new features it introduces. We track minor and patch releases through either full merges or selective cherry-picking of security fixes.

We actively maintain a single major version at a time, though transitional overlap may occur during migration periods. Features and bug fixes for our customizations may be introduced at any point during a version's active maintenance lifecycle; such changes should not introduce breaking changes. As we begin transitioning to the next upstream release, development activity on the current version gradually decreases. We eat our own dog food. Every major release we've forked has been running (or, for v7, will run) on our production server for over a year since the announcement of the CLARIN-DSpace release.

### Upcoming Releases

We plan to release a version based on DSpace 9 in the second half of 2026. At this time, we intend to skip DSpace 10.
