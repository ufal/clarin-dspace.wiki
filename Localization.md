> ⚠️ **This page is outdated.** See [Language Localisation](Language-localisation) for newer (but also stale) instructions.

## These instructions apply to versions before 2017.04; for 2017.04 and later see also [[Language localisation]]

The following sections describe steps that need to be taken in order to provide the repository in a different language. Basically the changes that were done in [#459](/ufal/lindat-dspace/pull/459) and [0e1454](/ufal/lindat-dspace/commit/0e1454f387d37d69fb2b71a29e3bf1a7b48a304e) minus the work in *.java and *.xsl files which internationalized missed strings.

To jump start the translations it's worth checking whether upstream dspace was translated into the target language. See [dspace-xmlui-lang](https://github.com/DSpace/dspace-xmlui-lang/tree/master/src/main/webapp/i18n) project and/or [DSpace I18n support page](https://wiki.duraspace.org/pages/viewpage.action?pageId=19006307).

## Configuration
Start witch setting supported.locales in local.properties, eg. `supported.locales = en, cs`.

## Translating UI
Most of the UI strings are located in messages.xml file, you'll need to provide your own translation of this file, name it messages_LOC.xml where LOC is the supported locale you've added in the previous step. You can start by copying [messages.template](/ufal/lindat-dspace/blob/lindat/utilities/project_helpers/bits/messages.template) into [dspace/modules/xmlui/src/main/webapp/i18n](/ufal/lindat-dspace/tree/lindat/dspace/modules/xmlui/src/main/webapp/i18n)

The rest of the UI strings are in javascript files, currently each of the files carries its dictionary. Search for i18n.load and provide your own translation either replace the old ones or add a new i18n.load("LOC"... call the files can be [[overlaid|Overlays]].
```
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/dragndrop.js
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/fileupload.js
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/bootstrap/js/ufal.min.js
```

If you have changed [input-forms.xml](/ufal/lindat-dspace/tree/lindat/dspace/config/input-forms.xml) you'll need to add message keys into them and put the values into messages.xml and messages_LOC.xml. If there are many changes you might try using [this gist](https://gist.github.com/kosarko/e1f88d88f9b84372de273b0388077a5b) that will replace the values in input-forms file you supply and writes a "messages" file, you can then paste the result into your messages.


## Translating static content
Put the translations into [/dspace-xmlui/src/main/webapp/themes/UFAL/lib/html/LOC](/ufal/lindat-dspace/tree/lindat/dspace-xmlui/src/main/webapp/themes/UFAL/lib/html/) check the `cs/` dir to see which files need translating or see [d9d0ae](/ufal/lindat-dspace/commit/d9d0aef0ef0d9b2d95a4bda46ba51a890b3dcd2e)(basis for the czech translations, bit outdated now). Notice the files come in pairs there is always .xml and .html, the .html needs to be well-formed xml! Notice the dummy.* file in cs/. The [logic](/ufal/lindat-dspace/blob/lindat/dspace-xmlui/src/main/webapp/themes/UFAL/lib/xsl/core/global-variables.xsl#L70) choosing the correct files is based on url and locale. With url `xmlui/page/FILE` it first checks whether `FILE.xml` exists in default location ie. ([/dspace-xmlui/src/main/webapp/themes/UFAL/lib/html/FILE.xml](/ufal/lindat-dspace/tree/lindat/dspace-xmlui/src/main/webapp/themes/UFAL/lib/html/)), then it checks whether also LOC/FILE.xml exists and includes that if it does, if it does not exist it includes LOC/dummy.xml. Which in our case says something like "sorry, no translation yet. check the english version LINK".

## Deposition license
If you haven't set per collection licenses [default.license](/ufal/lindat-dspace/blob/lindat/dspace/config/default.license) is displayed and stored. When user is viewing the repository with different then english locale, we show (on /xmlui/page/contract) an alternative license ([configurable](/ufal/lindat-dspace/pull/491/files#diff-e778c2e230eb54ef836aebaa28baafc2R274). In the current setup we always store the default one, page/contract explains this to the user.
There are few more deatils in [#491](/ufal/lindat-dspace/pull/491)


## Flags
At the moment flags (to switch between languages) are part of [[lindat common]] ie. they are expected in [/themes/UFAL/lib/lindat/public/img/flags/](https://github.com/ufal/lindat-dspace/pull/459/files#diff-5ef3950b78d9022fd7a023e84d598a62R432)



## Issues