// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Instance: app-menu-admin
InstanceOf: AppMenu
Title: "Admin menu"
Description: "The menu of the admin role: lists of the organization with the detail pages they open."
Usage: #example
* insert MenuMeta(Admin menu)
* insert MenuForRole(admin)
* insert MenuList(/encounters, Encounters, encounters, encounter-list)
* insert LabelTranslation(de, Begegnungen)
* insert HiddenDetail(/encounters/:id, encounter-page)
* insert MenuList(/patients, Patients, patients, patient-list)
* insert LabelTranslation(de, Patienten)
* insert HiddenDetail(/patients/:id, patient-chart)
* insert MenuList(/practitioners, Practitioners, practitioners, practitioner-list)
* insert MenuList(/healthcare-services, Services, services, healthcare-service-list)

Instance: app-menu-practitioner
InstanceOf: AppMenu
Title: "Practitioner menu"
Description: "The menu of the practitioner role: own encounters and the patients who shared their data."
Usage: #example
* insert MenuMeta(Practitioner menu)
* insert MenuForRole(practitioner)
* insert MenuList(/encounters, Encounters, encounters, encounter-list)
* insert HiddenDetail(/encounters/:id, encounter-page)
* insert MenuList(/patients, Patients, patients, patient-list-practitioner)
* insert HiddenDetail(/patients/:id, patient-chart)

Instance: app-menu-receptionist
InstanceOf: AppMenu
Title: "Receptionist menu"
Description: "The menu of the receptionist role. Scheduling is a component of the renderer."
Usage: #example
* insert MenuMeta(Receptionist menu)
* insert MenuForRole(receptionist)
* insert MenuList(/patients, Patients, patients, patient-list)
* insert HiddenDetail(/patients/:id, patient-chart)
* insert MenuComponent(/scheduling, Scheduling, scheduling, organization-scheduling)
* insert MenuList(/prescriptions, Prescriptions, prescriptions, prescriptions)
