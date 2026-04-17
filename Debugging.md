> ⚠️ **This page is stale and is kept for reference only.** For current troubleshooting, see [Problems & Errors](Problems-errors).

# Debugging

# Hibernate

## Log all queries

Add to `utilities/src/main/resources/hibernate.cfg.xml`
```
<property name="hibernate.show_sql">true</property>
```
or add to dspace/config/log4j.properties 
```
log4j.logger.org.hibernate.SQL=DEBUG, HIBERNATE
log4j.additivity.org.hibernate=false
log4j.appender.HIBERNATE=org.dspace.app.util.DailyFileAppender
log4j.appender.HIBERNATE.File=${log.dir}/hibernate.log
log4j.appender.HIBERNATE.DatePattern=yyyy-MM-dd
log4j.appender.HIBERNATE.MaxLogs=0
log4j.appender.HIBERNATE.layout=org.apache.log4j.PatternLayout
log4j.appender.HIBERNATE.layout.ConversionPattern=%d %-5p %c @ %m%n
```

## Statistics

Uncomment in `utilities/src/main/resources/hibernate.cfg.xml`
```
<property name="hibernate.generate_statistics">true</property>
```

