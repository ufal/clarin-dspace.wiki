# Installing under Windows

* ensure you have `make`
* delete file sources in `utilities/project_helpers` and create it executing ```junction sources ..\..\``` instead (junction is a M$ utility)
* ensure `lr.common.theme` is set to windows directory or it can get cloned into directory relative to git home dir
* you may need to `link tomcat\bin\{dspace.dir}` to your installation directory
* import utilities.sql into postgres from command line e.g., `psql -p 5432 -U dspace -f utilities.sql`
