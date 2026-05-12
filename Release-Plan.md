# **DRAFT** CLARIN DSpace Release Plan



## Upstream DSpace Release Context

DSpace follows an annual major release cycle (typically June) with support for 3 consecutive major versions:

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
    CLARIN-DSpace@7 :active, c7, 2025-06, until c9
    Expected CLARIN-DSpace@9.x release :milestone, c9, 2026-10, 1d


```

The EOL dates for dependencies are the end of public/oss/security support. There might be commercial support available after that date. With Hibernate ORM version < 7.0 the actual "stable support" dates are unspecified, so the dates in the charts are the release dates of the last patch version.

