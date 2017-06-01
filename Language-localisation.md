In localising clarin-dspace for a particular language, the following steps should be taken:

1. Determine the two-letter locale language code (e.g., "de" for German).
2. Create your locale versions of the XML messages file, JS messages file, and license, copied from the English versions:
  - XML: `dspace-xmlui/src/main/webapp/i18n/messages.xml` -> `dspace/modules/xmlui/src/main/webapp/i18n/messages_de.xml` 
  - JS: `dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/messages/messages.js` -> `dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/messages/messages_de.js`
  - license: `dspace/config/licenses/default.license` -> `dspace/config/licenses/alternative_de.license`
3. Create a locale-specific subdirectory (e.g., `dspace-xmlui/src/main/webapp/themes/UFAL/lib/html/de/`) with a copy of your static HTML pages (at least those which require localisation).
4. Translate the XML messages, JS messages, license and static HTML pages.
5. Set the locale parameter value in the last line of the JS messages file (e.g., `jQuery.i18n.load('de', messages)`;
5. Update your front-end appropriately (if using lindat-common, you probably want to add a language flag icon and translated versions of your footer and header).
6. Add the new locale to supported.locales in your local.properties.
7. Make a git pull request to include your XML/JS message and license translations in the main clarin-dspace branch (https://github.com/ufal/clarin-dspace/wiki/Code-contributions).

When upgrading your clarin-dspace repository to a new release, there may be new messages (XML and/or JS) needing translation. You can check for missing translations with `check-message-translations.py`, using a locale argument:

`$ python utilities/project_helpers/scripts/check-message-translations.py de`

There is also a script which checks for missing and superflous keys relative to what is referenced in the code (although this is not totally reliable since some keys are generated dynamically):

`$ python utilities/project_helpers/scripts/check-message-usages.py de`
