// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Profile: BedaEMRPatient
Id: beda-emr-patient
Title: "Beda EMR Patient"
Parent: Patient
Description: "Example of the change of default elements"

* insert BedaLicense
* name 1..1
* name.family 1..1
* name.given 1..*
