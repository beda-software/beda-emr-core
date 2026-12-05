// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

CodeSystem: SortOrderCS
Title: "Sort Order Code System"
* insert BedaLicense
* #asc "Ascending" "Sort the items in increasing order."
* #desc "Descending" "Sort the items in decreasing order."

ValueSet: SortOrderVS
Title: "Sort Order Value Set"
* insert BedaLicense
* codes from system SortOrderCS

Extension: DefaultSort
Id: defaultSort
Title: "Default Sort"
Description: "Default sort extension"
* insert BedaLicense
* extension contains
    linkId 1..1 and
    sort 1..1
* extension[linkId].value[x] only string
* extension[linkId] ^short = "Link ID for default sort column"
* extension[sort].value[x] only code
* extension[sort].valueCode from SortOrderVS (required)
* extension[sort] ^short = "Default sort order"
