# Overview

The following tasks have been successfully implemented for the development phase of the CLARIN DSpace wokshop.


| Name          | Issue link    | Time Estimation | Status        | 
| ------------- | ------------- | --------------- | ------------- | 
| Big uploads / downloads | [469](../issues/469) | 1 week | Implemented by LINDAT/CLARIN, merged, used in production. 
| Improve bibliographic formats/exports | [625](../issues/625) | 2 weeks | Implemented by LINDAT/CLARIN, merged, used in production. |
| Upload from cloud storage| [507](../issues/507) | 3 weeks | Implemented google drive integration by LINDAT/CLARIN, PR open for several weeks, used on staging. |
| Simplify Localisations/Overlays| [622](../issues/622) [519](../issues/519) [624](../issues/624) | 2 weeks | Implemented by CLARIN.SI (Cyprian Laskowski), PR (https://github.com/ufal/clarin-dspace/pull/755) was merged, several are still being reviewed, used on staging. |
| Better integration with other services| [623](../issues/623) | 2 weeks | Implemented by LINDAT/CLARIN, several REST API bugs have been fixed (e.g., [752](../issues/752), [747](../issues/747), [674](../issues/674), [613](../issues/613), [614](../issues/614)), that are used in integrations and pyclarindspace package (https://github.com/ufal/pyclarindspace) was created that can be used for full automated access to public resources (see https://github.com/ufal/pyclarindspace/tree/master/notebook-examples). Improved other service integration with clarin-dspace ([749](../issues/749), [663](../issues/663)). |
| Annual Reports| [621](../issues/621) | 2 weeks | Implemented by LINDAT/CLARIN in https://github.com/ufal/lindat_piwik_reports, integrated with clarin-dspace in a PR open for several weeks, used already on staging. |
| Authorisation via federated login | [627](../issues/627) | 1 weeks | Implemented by LINDAT/CLARIN, merged, used in production. |
| At least basic data analysis and preview | [205](../issues/205) | 4 days | Implemented by LINDAT/CLARIN, fixed the preview behavior ([698](../issues/698), [701](../issues/701)), merged into production. pyclarindspace package (https://github.com/ufal/pyclarindspace) can be used to do data preview and analyses, (see https://github.com/ufal/pyclarindspace/blob/master/notebook-examples/basic_1_simple_data_get.ipynb). |
| Email if we find out too many downloads | [565](../issues/565) | 2 days | Implemented by LINDAT/CLARIN, has PR, waiting for review. |
