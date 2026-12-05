// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

CodeSystem: MDEditorFeaturesCS
Title: "Markdown Editor Features Code System"
* insert BedaLicense
* #image "Image upload" "Enable image upload feature"

ValueSet: MDEditorFeaturesVS
Title: "Markdown Editor Features Value Set"
* insert BedaLicense
* codes from system MDEditorFeaturesCS

Extension: MDEditorFeature
Id: mdEditorFeature
Title: "Markdown Editor Feature"
Description: "Markdown editor feature extension"
* insert BedaLicense
* valueCode from MDEditorFeaturesVS (required)
