// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Extension: PrintableCover
Id: printable-cover
Title: "Printable Cover"
Description: "Full cover page shown before the main document — either an image attachment or a FHIRPath expression rendered as markdown. A page break is inserted after it."
* insert BedaLicense
* value[x] only Attachment or Expression or string
