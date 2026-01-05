# RTD Production GTFS Validation Errors

**Feed:** `https://www.rtd-denver.com/files/gtfs/google_transit.zip`
**Validation Date:** January 5, 2026
**Total Errors:** 7,572
**Total Warnings:** 7

---

## Executive Summary

RTD's published production GTFS feed contains **7,572 fare rule policy warnings**. These warnings relate to fare zone assignments and potential fare calculation conflicts in trip planners.

**Important:** These are NOT GTFS specification violations. The feed is structurally valid and actively consumed by Google Maps, Apple Maps, and other trip planners.

---

## Error Breakdown

| Category | Count | Description |
|----------|-------|-------------|
| Local Fare Zone Stops | 7,441 | Stops in `local_fare_zone` assigned $10 airport fare |
| Free Service Zone Stops | 57 | Stops in `free_service` zone assigned $10 airport fare |
| Fare Network Conflicts | 14 | Network-level fare rule conflicts |
| Summary Messages | 60 | Duplicate/repeated error messages |

---

## Category 1: Fare Network Conflicts (14 errors)

| Error |
|-------|
| Network 'free_ride_service' has both $2.75 and $10.00 fares, creating $12.75 cumulative fare |
| Network 'standard_fare_network' has both $2.75 and $10.00 fares, creating $12.75 cumulative fare |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'free_service' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'free_service' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'local_fare_zone' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' (areas: 'local_fare_zone' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' from airport area 'airport_fare_zone' |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' from 'airport_fare_zone' to 'airport_fare_zone' |
| Unauthorized $10.00 airport fare: Network 'free_ride_service' to airport area 'airport_fare_zone' |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'free_service' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'free_service' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'local_fare_zone' to 'free_service') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' (areas: 'local_fare_zone' to 'local_fare_zone') |
| Unauthorized $10.00 airport fare: Network 'standard_fare_network' from 'airport_fare_zone' to 'airport_fare_zone' |

---

## Category 2: Free Service Zone Stops (57 stops)

Stops in the `free_service` zone (MallRide, downtown Denver) assigned $10 airport fare:

| Stop ID | Stop Name |
|---------|-----------|
| 10101 | Union Station Loop |
| 17710 | 17th St & Glenarm [ Y Stop ] |
| 22351 | 16th Street & Larimer St |
| 22352 | 16th Street & Lawrence St |
| 22353 | 16th Street & Arapahoe St |
| 22354 | 16th Street & Curtis St |
| 22355 | 16th Street & Champa St |
| 22356 | 16th Street & Stout St |
| 22357 | 16th Street & California St |
| 22358 | 16th Street & Welton St |
| 22359 | 16th Street & Glenarm Pl |
| 22360 | 16th Street & Tremont Pl |
| 22361 | 16th Street & Court Pl |
| 22362 | 16th Street & Cleveland Pl |
| 22363 | 16th Street & Court Pl |
| 22364 | 16th Street & Tremont Pl |
| 22365 | 16th Street & Glenarm Pl |
| 22366 | 16th Street & Welton St |
| 22367 | 16th Street & California St |
| 22368 | 16th Street & Stout St |
| 22369 | 16th Street & Champa St |
| 22370 | 16th Street & Curtis St |
| 22371 | 16th Street & Arapahoe St |
| 22372 | 16th Street & Lawrence St |
| 22373 | 16th Street & Larimer St |
| 23485 | Civic Center Loop |
| 25422 | 16th Street & Wazee St |
| 25423 | 16th Street & Wynkoop St |
| 25424 | 16th Street & Wazee St |
| 25425 | 16th Street & Wynkoop St |
| 26118 | Civic Center Loop |
| 33570 | 16th Street & Blake St |
| 33646 | Union Station |
| 33647 | Union Station |
| 34296 | 19th St & Blake St |
| 34297 | 19th St & Lawrence St |
| 34298 | 19th St & Curtis St |
| 34299 | 19th St & Stout St |
| 34300 | Broadway & 18th St |
| 34302 | Lincoln St & 17th Ave |
| 34303 | 18th St & Glenarm Pl |
| 34304 | 18th St & California St |
| 34305 | 18th St & Curtis St |
| 34306 | 18th St & Lawrence St |
| 34307 | 18th St & Market St |
| 34308 | 18th St & Wazee St |
| 34310 | Union Station Gate B13 |
| 34319 | Union Station Gate B22 |
| 34321 | Union Station Gate B2 |
| 34330 | Union Station Gate B11 |
| 34379 | 16th Street & Blake St |
| 34380 | 16th Street & Market St |
| 34381 | 16th Street & Market St |
| 35037 | Civic Center Station Gate 7 |
| 35039 | Civic Center Station Gate 9 |
| 35193 | 16th Street & Wewatta St |
| 35194 | 16th Street & Wewatta St |

---

## Category 3: Local Fare Zone Stops (7,441 stops)

All system stops in the `local_fare_zone` are assigned $10 airport fare rules. Due to the large number, stops are grouped by area.

### Stop Count by Prefix

| Area/Prefix | Approximate Count |
|-------------|-------------------|
| Downtown Denver (100xx-399xx) | ~3,500 |
| Aurora (400xx-499xx) | ~800 |
| Lakewood/Golden (500xx-599xx) | ~600 |
| Boulder County (600xx-699xx) | ~500 |
| Broomfield/Westminster (700xx-799xx) | ~400 |
| Thornton/Northglenn (800xx-899xx) | ~400 |
| Centennial/Highlands Ranch (900xx-999xx) | ~300 |
| Other areas | ~941 |

### Complete Stop List (7,441 stops)

<details>
<summary>Click to expand full list of local_fare_zone stops</summary>


| Stop ID | Stop Name |
|---------|-----------|
| 10007 | W 100th Ave & Pecos St |
| 10008 | W 100th Ave & Ura Ln |
| 10009 | W 100th Ave & Ura Ln |
| 10013 | 100th Ave & York St |
| 10014 | W 104th Ave & Croke Dr |
| 10016 | W 104th Ave & Croke Dr |
| 10020 | W 104th Ave & Huron St |
| 10021 | W 104th Ave & Livingston Dr |
| 10022 | W 104th Ave & Livingston Dr |
| 10024 | W 104th Ave & Quivas St |
| 10025 | W 104th Ave & Quivas St |
| 10028 | 106th & Melody Transfer Center Gate C |
| 10038 | W 10th Ave & Decatur St |
| 10039 | W 10th Ave & Depew St |
| 10040 | W 10th Ave & Depew St |
| 10044 | W 10th Ave & Federal Blvd |
| 10045 | W 10th Ave & Federal Blvd |
| 10048 | W 10th Ave & Gray St |
| 10049 | W 10th Ave & Gray St |
| 10050 | W 10th Ave & Hooker St |
| 10051 | W 10th Ave & Hooker St |
| 10055 | W 10th Ave & Jay St |
| 10056 | Jersey St & 10th Ave |
| 10057 | W 10th Ave & Kendall St |
| 10060 | W 10th Ave & Julian St |
| 10061 | W 10th Ave & Knox Ct |
| 10062 | 10th Ave & Leyden St |
| 10063 | 10th Ave & Leyden St |
| 10066 | W 10th Ave & Meade St |
| 10067 | W 10th Ave & Meade St |
| 10068 | 10th Ave & Monaco Pkwy |
| 10069 | 10th Ave & Monaco Pkwy |
| 10070 | W 10th Ave & Perry St |
| 10071 | W 10th Ave & Perry St |
| 10073 | W 10th Ave & Raleigh St |
| 10074 | W 10th Ave & Teller St |
| 10075 | W 10th Ave & Sheridan Blvd |
| 10076 | W 10th Ave & Sheridan Blvd |
| 10077 | W 10th Ave & Stuart St |
| 10081 | W 10th Ave & Winona Ct |
| 10082 | W 10th Ave & Winona Ct |
| 10083 | W 10th Ave & Wolff St |
| 10084 | W 10th Ave & Xavier St |
| 10090 | W 112th Ave & Federal Blvd |
| 10091 | W 112th Ave & Federal Blvd |
| 10094 | W 112th Ave & Sheridan Blvd |
| 10095 | W 112th Ave & Vrain St |
| 10096 | W 112th Ave & Vrain St |
| 10097 | Downtown Boulder Station Gate B |
| 10099 | 11th Ave & Boston St |
| 10100 | 11th Ave & Boston St |
| 10102 | 11th Ave & Dayton St |
| 10103 | 11th Ave & Dayton St |
| 10108 | 11th Ave & Galena St |
| 10109 | 11th Ave & Galena St |
| 10116 | 11th Ave & Havana St |
| 10117 | 11th Ave & Havana St |
| 10120 | 11th Ave & Joliet St |
| 10121 | 11th Ave & Joliet St |
| 10122 | 11th Ave & Lansing St |
| 10125 | 11th Ave & Magnolia St |
| 10126 | 11th Ave & Moline St |
| 10127 | 11th Ave & Moline St |
| 10128 | 11th Ave & Niagara St |
| 10129 | 11th Ave & Nome St |
| 10130 | 11th Ave & Nome St |
| 10132 | 11th Ave & Oneida St |
| 10133 | 11th Ave & Oneida St |
| 10136 | 11th Ave & Peoria St |
| 10137 | 11th Ave & Pontiac St |
| 10139 | 11th Ave & Quebec St |
| 10140 | 11th Ave & Quebec St |
| 10141 | 11th Ave & Rosemary St |
| 10142 | 11th Ave & Rosemary St |
| 10154 | 120th Ave & Grant St |
| 10155 | 120th Ave & Grant St |
| 10158 | 120th Ave & Washington St |
| 10159 | 12th Ave & Broadway |
| 10160 | 12th Ave & Corona St |
| 10161 | 12th Ave & Downing St |
| 10162 | 12th Ave & Elizabeth St |
| 10163 | 12th Ave & Elizabeth St |
| 10166 | 12th Ave & Fillmore St |
| 10167 | 12th Ave & Fillmore St |
| 10168 | 12th Ave & Grant St |
| 10169 | 12th Ave & Grant St |
| 10170 | 12th Ave & Humboldt St |
| 10171 | 12th Ave & Humboldt St |
| 10174 | 12th Ave & Josephine St |
| 10175 | 12th Ave & Madison St |
| 10176 | 12th Ave & Madison St |
| 10177 | 12th Ave & Pennsylvania St |
| 10178 | 12th Ave & Pennsylvania St |
| 10179 | 12th Ave & Race St |
| 10180 | 12th Ave & Race St |
| 10181 | 12th Ave & Steele St |
| 10182 | 12th Ave & Steele St |
| 10186 | 12th Ave & Washington St |
| 10187 | 12th Ave & Washington St |
| 10188 | 12th Ave & Gilpin St |
| 10189 | 12th Ave & Gilpin St |
| 10190 | 12th Ave & York St |
| 10201 | W 13th Ave & Broadway |
| 10204 | W 13th Ave & Cherokee St |
| 10205 | 13th Ave & Colorado Blvd |
| 10209 | W 13th Ave & Elati St |
| 10211 | 13th Ave & Garfield St |
| 10224 | Decatur / Federal Station Gate H |
| 10228 | W 14th Ave & Galapago St |
| 10230 | W 14th Ave & Irving St |
| 10232 | W 14th Ave & Java Ct |
| 10235 | W 14th Ave & Newland St |
| 10236 | W 14th Ave & Newland St |
| 10238 | W 14th Ave & Pierce St |
| 10252 | 15th St & Canyon Blvd |
| 10254 | 15th St & Central St |
| 10273 | 16th St & Boulder St |
| 10277 | 17th Ave & Broadway |
| 10280 | 17th Ave & Clarkson St |
| 10281 | 17th Ave & Cook St |
| 10284 | 17th Ave & Esplanade |
| 10285 | 17th Ave & Esplanade |
| 10287 | W 17th Ave & Federal Blvd |
| 10288 | 17th Ave & Fillmore St |
| 10289 | 17th Ave & Fillmore St |
| 10290 | 17th Ave & Franklin St |
| 10291 | 17th Ave & Garfield St |
| 10292 | 17th Ave & Garfield St |
| 10295 | W 17th Ave & Grove St |
| 10300 | W 17th Ave & Irving St |
| 10301 | W 17th Ave & Irving St |
| 10303 | W 17th Ave & King St |
| 10304 | W 17th Ave & King St |
| 10307 | 17th Ave & Logan St |
| 10308 | 17th Ave & Madison St |
| 10311 | W 17th Ave & Meade St |
| 10313 | W 17th Ave & Meade St |
| 10314 | 17th Ave & Downing St |
| 10316 | W 17th Ave & Perry St |
| 10317 | W 17th Ave & Perry St |
| 10320 | 17th Ave & Race St |
| 10321 | W 17th Ave & Sheridan Blvd |
| 10323 | 17th Ave & Steele St |
| 10325 | 17th Ave & Steele St |
| 10326 | W 17th Ave & Stuart St |
| 10327 | W 17th Ave & Stuart St |
| 10328 | W 17th Ave & Utica St |
| 10329 | W 17th Ave & Utica St |
| 10330 | 17th Ave & Williams St |
| 10331 | W 17th Ave & Wolff St |
| 10332 | W 17th Ave & Wolff St |
| 10333 | W 17th Ave & Yates St |
| 10334 | W 17th Ave & Yates St |
| 10335 | 17th Ave & Josephine St |
| 10336 | 18th Ave & Downing St |
| 10338 | 18th Ave & Emerson St |
| 10339 | 18th Ave & Franklin St |
| 10340 | 18th Ave & Grant St |
| 10341 | 18th Ave & High St |
| 10345 | 18th Ave & Washington St |
| 10346 | 18th Ave & York St |
| 10353 | 19th Ave & Biscay St |
| 10354 | 19th Ave & Broadway |
| 10355 | 19th Ave & Ceylon St |
| 10357 | 19th Ave & Grant St |
| 10359 | 19th Ave & Pearl St |
| 10363 | 19th St & Tyler Rd |
| 10364 | 20th St & Bluff St |
| 10365 | 19th St & Avocado Rd |
| 10366 | 19th St & Avocado Rd |
| 10367 | 19th St & Cedar Ave |
| 10368 | 19th St & Elder Ave |
| 10369 | 19th St & Elder Ave |
| 10372 | 19th St & Floral Dr |
| 10373 | 19th St & Jackson St |
| 10374 | 19th St & Forest Ave |
| 10375 | 19th St & Glenwood Dr |
| 10379 | 19th St & Joslin Ct |
| 10381 | 19th St & Kalmia Ave |
| 10383 | 19th St & Market St |
| 10384 | 19th St & Norwood Ave |
| 10385 | 19th St & Norwood Ave |
| 10386 | 20th St & Pine St |
| 10388 | 19th St & Poplar Ave |
| 10389 | 19th St & Riverside Ave |
| 10391 | 19th St & Upland Ave |
| 10392 | 19th St & Upland Ave |
| 10393 | 19th St & Yarmouth Ave |
| 10398 | W 1st Ave & Bannock St |
| 10399 | W 1st Ave & Bannock St |
| 10406 | W 1st Ave & Chase St |
| 10407 | W 1st Ave & Chase St |
| 10413 | 1st Ave & Fillmore Plaza |
| 10422 | W 1st Ave & Fenton St |
| 10423 | W 1st Ave & Fenton St |
| 10427 | 1st Ave & Garfield St |
| 10436 | W 1st Ave & Harlan St |
| 10437 | W 1st Ave & Harlan St |
| 10438 | 1st Ave & Harrison St |
| 10443 | W 1st Ave & Ingalls St |
| 10444 | 1st Ave & Harrison St |
| 10445 | W 1st Ave & Jay St |
| 10447 | W 1st Ave & Knox Ct |
| 10449 | W 1st Ave & Lamar St |
| 10450 | W 1st Ave & Lamar St |
| 10453 | 1st Ave & Madison St |
| 10454 | 1st Ave & Madison St |
| 10457 | W 1st Ave & Meade St |
| 10458 | W 1st Ave & Meade St |
| 10459 | W 1st Ave & Newland St |
| 10460 | W 1st Ave & Newland St |
| 10466 | W 1st Ave & Perry St |
| 10467 | W 1st Ave & Perry St |
| 10469 | W 1st Ave & Quay St |
| 10471 | W 1st Ave & Sheridan Blvd |
| 10472 | W 1st Ave & Sheridan Blvd |
| 10473 | 1st Ave & Steele St |
| 10476 | W 1st Ave & Stuart St |
| 10477 | W 1st Ave & Stuart St |
| 10478 | W 1st Ave & Teller St |
| 10480 | 1st Ave & University Blvd |
| 10481 | 1st Ave & University Blvd |
| 10484 | W 1st Ave & Vrain St |
| 10485 | W 1st Ave & Vrain St |
| 10490 | W 1st Ave & Wolff St |
| 10491 | W 1st Ave & Wolff St |
| 10492 | W 1st Ave & Yates St |
| 10493 | W 1st Ave & Yates St |
| 10496 | W 20th Ave & Allison St |
| 10497 | W 20th Ave & Allison St |
| 10499 | W 20th Ave & Bell Ct |
| 10500 | W 20th Ave & Bell Ct |
| 10502 | W 20th Ave & Carr St |
| 10503 | W 20th Ave & Cody St |
| 10504 | W 20th Ave & Depew St |
| 10505 | W 20th Ave & Depew St |
| 10506 | W 20th Ave & Garrison St |
| 10507 | W 20th Ave & Glen Ayr Dr |
| 10509 | W 20th Ave & Harlan St |
| 10510 | W 20th Ave & Harlan St |
| 10511 | W 20th Ave & Independence St |
| 10512 | W 20th Ave & Independence St |
| 10513 | W 20th Ave & Jay St |
| 10515 | W 20th Ave & Kipling St |
| 10516 | W 20th Ave & Kipling St |
| 10517 | W 20th Ave & Lewis St |
| 10518 | W 20th Ave & Lewis St |
| 10520 | W 20th Ave & Marshall St |
| 10521 | W 20th Ave & Moore St |
| 10522 | W 20th Ave & Nelson St |
| 10523 | W 20th Ave & Newland St |
| 10524 | W 20th Ave & Owens Ct |
| 10525 | W 20th Ave & Owens Ct |
| 10527 | W 20th Ave & Reed St |
| 10528 | W 20th Ave & Reed St |
| 10529 | W 20th Ave & Robb St |
| 10530 | W 20th Ave & Quail Dr |
| 10532 | W 20th Ave & Simms St |
| 10533 | W 20th Ave & Simms St |
| 10534 | W 20th Ave & Teller St |
| 10535 | W 20th Ave & Teller St |
| 10536 | W 20th Ave & Winfield Dr |
| 10537 | W 20th Ave & Urban Dr |
| 10538 | W 20th Ave & Wadsworth Blvd |
| 10539 | W 20th Ave & Wadsworth Blvd |
| 10540 | W 20th Ave & Willow Ct |
| 10541 | W 20th Ave & Willow Ct |
| 10542 | W 20th Ave & Youngfield St |
| 10550 | 20th St & Larimer St |
| 10552 | 20th St & Mapleton Ave |
| 10553 | 20th St & Mesa Dr |
| 10554 | 20th St & Pine St |
| 10556 | 22nd Ave & Downing St |
| 10557 | 22nd Ave & Clarkson St |
| 10558 | 22nd Ave & Emerson St |
| 10568 | 23rd Ave & Albion St |
| 10569 | 23rd Ave & Birch St |
| 10570 | 23rd Ave & Birch St |
| 10574 | 23rd Ave & Dexter St |
| 10575 | 23rd Ave & Dexter St |
| 10576 | 23rd Ave & Elm St |
| 10577 | 23rd Ave & Elm St |
| 10582 | 23rd Ave & Glencoe St |
| 10583 | 23rd Ave & Glencoe St |
| 10585 | 23rd Ave & Holly St |
| 10586 | 23rd Ave & Holly St |
| 10591 | 23rd Ave & Jasmine St |
| 10592 | 23rd Ave & Jasmine St |
| 10595 | 23rd Ave & Leyden St |
| 10596 | 23rd Ave & Leyden St |
| 10599 | 23rd Ave & Monaco Pkwy |
| 10600 | 23rd Ave & Monaco Pkwy |
| 10601 | 23rd Ave & Oneida St |
| 10602 | 23rd Ave & Oneida St |
| 10605 | 23rd Ave & Pontiac St |
| 10606 | 23rd Ave & Pontiac St |
| 10607 | 23rd Ave & Pratt St |
| 10608 | 23rd Ave & Pratt St |
| 10609 | 23rd Ave & Quebec St |
| 10624 | W 26th Ave & Alcott St |
| 10625 | W 26th Ave & Alcott St |
| 10630 | W 26th Ave & Benton St |
| 10633 | W 26th Ave & Chase St |
| 10634 | W 26th Ave & Clay St |
| 10642 | W 26th Ave & Fenton St |
| 10643 | W 26th Ave & Fenton St |
| 10650 | W 26th Ave & Ingalls St |
| 10651 | W 26th Ave & Ingalls St |
| 10656 | W 26th Ave & Kendall St |
| 10657 | W 26th Ave & Kendall St |
| 10661 | W 26th Ave & Lamar St |
| 10665 | W 26th Ave & Newland St |
| 10666 | W 26th Ave & Newton St |
| 10667 | W 26th Ave & Newton St |
| 10671 | W 26th Ave & Pierce St |
| 10672 | W 26th Ave & Quay St |
| 10675 | W 26th Ave & Quitman St |
| 10676 | W 26th Ave & Quitman St |
| 10679 | W 26th Ave & Teller St |
| 10680 | W 26th Ave & Sheridan Blvd |
| 10688 | W 26th Ave & Teller St |
| 10689 | W 26th Ave & Tennyson St |
| 10690 | W 26th Ave & Tennyson St |
| 10693 | W 26th Ave & Vrain St |
| 10694 | W 26th Ave & Wadsworth Blvd |
| 10695 | W 26th Ave & Wadsworth Blvd |
| 10696 | W 26th Ave & Wolff St |
| 10699 | W 26th Ave & Yates St |
| 10705 | 28th Ave & Columbine St |
| 10706 | 28th Ave & Columbine St |
| 10708 | 28th Ave & Fillmore St |
| 10709 | 28th Ave & Fillmore St |
| 10714 | 28th Ave & Race St |
| 10715 | 28th Ave & Race St |
| 10716 | 28th Ave & Steele St |
| 10717 | 28th Ave & Steele St |
| 10719 | Williams St & 28th Ave |
| 10720 | 28th Ave & York St |
| 10721 | 28th Ave & York St |
| 10723 | 3900 Block 28th St |
| 10725 | 28th St & Iris Ave |
| 10726 | 28th St & CO 119 |
| 10727 | 28th St & Kalmia Ave |
| 10728 | 28th St & Kalmia Ave |
| 10729 | 28th St & Mapleton Ave |
| 10730 | 28th St & Mapleton Ave |
| 10734 | 28th St & Winding Trail Dr |
| 10735 | 29th Ave & Bellaire St |
| 10736 | 29th Ave & Bellaire St |
| 10741 | 29th Ave & Clermont St |
| 10742 | 29th Ave & Birch St |
| 10743 | 29th Ave & Colorado Blvd |
| 10744 | 29th Ave & Colorado Blvd |
| 10745 | 29th Ave & Dahlia St |
| 10747 | 29th Ave & Dexter St |
| 10748 | 29th Ave & Elm St |
| 10749 | 29th Ave & Fairfax St |
| 10754 | 29th Ave & Forest St |
| 10755 | 29th Ave & Forest St |
| 10758 | 29th Ave & Hudson St |
| 10759 | 29th Ave & Hudson St |
| 10764 | 29th Ave & Ivanhoe St |
| 10765 | 29th Ave & Ivanhoe St |
| 10766 | 29th Ave & Jackson St |
| 10767 | 29th Ave & Jasmine St |
| 10768 | 29th Ave & Kearney St |
| 10771 | 29th Ave & Krameria St |
| 10772 | 29th Ave & Leyden St |
| 10775 | 29th Ave & Monaco Pkwy |
| 10776 | 29th Ave & Monaco Pkwy |
| 10781 | 29th Ave & Oneida St |
| 10784 | 29th Ave & Quebec St |
| 10789 | 29th Ave & Richard Allen Ct |
| 10795 | W 29th Ave & Vallejo St |
| 10796 | W 29th Ave & Vallejo St |
| 10802 | W 29th Ave & Zuni St |
| 10811 | 30th Ave & Abilene St |
| 10812 | 30th Ave & Billings St |
| 10813 | 30th Ave & Billings St |
| 10814 | 30th Ave & Parklane Dr |
| 10815 | 30th Ave & Parklane Dr |
| 10816 | Peoria St & 30th Ave |
| 10817 | 30th Ave & Sable Blvd |
| 10818 | 30th Ave & Scranton St |
| 10819 | 30th Ave & Scranton St |
| 10820 | 30th Ave & Uvalda St |
| 10821 | 30th Ave & Uvalda St |
| 10822 | 30th Ave & Wheeling St |
| 10823 | 30th Ave & Victor St |
| 10824 | 30th Ave & Xanadu St |
| 10825 | 30th Ave & Xanadu St |
| 10828 | 30th St & Aurora Ave |
| 10829 | 30th St & Colorado Ave |
| 10833 | 30th St & Canyon Blvd |
| 10834 | 30th St & Arapahoe Ave |
| 10835 | 30th St & Euclid Ave |
| 10836 | 30th St & Euclid Ave |
| 10838 | 30th St & Glenwood Dr |
| 10840 | 30th St & Steelyard Pl |
| 10841 | 30th St & Mapleton Ave |
| 10842 | 30th St & Mapleton Ave |
| 10843 | 2100 Block 30th St |
| 10845 | 30th St & Valmont Rd |
| 10846 | 30th St & Valmont Rd |
| 10847 | 30th St & Walnut St |
| 10848 | 30th St & Walnut St |
| 10849 | 31st Ave & Columbine St |
| 10850 | 31st Ave & Franklin St |
| 10852 | 31st Ave & Race St |
| 10853 | 31st Ave & Williams St |
| 10854 | 31st Ave & York St |
| 10858 | Green Ct & W 32nd Ave |
| 10859 | W 32nd Ave & Green Ct |
| 10869 | W 32nd Ave & Chase St |
| 10870 | W 32nd Ave & Chase St |
| 10871 | W 32nd Ave & Clay St |
| 10872 | W 32nd Ave & Clay St |
| 10873 | W 32nd Ave & Eliot St |
| 10878 | W 32nd Ave & Federal Blvd |
| 10879 | W 32nd Ave & Federal Blvd |
| 10880 | W 32nd Ave & Fenton St |
| 10883 | W 32nd Ave & Gray St |
| 10888 | W 32nd Ave & Ingalls St |
| 10889 | W 32nd Ave & Ingalls St |
| 10891 | W 32nd Ave & Julian St |
| 10892 | W 32nd Ave & Julian St |
| 10895 | W 32nd Ave & Lamar St |
| 10896 | W 32nd Ave & Marshall St |
| 10897 | W 32nd Ave & Meade St |
| 10898 | W 32nd Ave & Meade St |
| 10903 | W 32nd Ave & Osceola St |
| 10904 | W 32nd Ave & Perry St |
| 10905 | W 32nd Ave & Pierce St |
| 10906 | W 32nd Ave & Pierce St |
| 10911 | W 32nd Ave & Sheridan Blvd |
| 10912 | W 32nd Ave & Sheridan Blvd |
| 10913 | W 32nd Ave & Stuart St |
| 10914 | W 32nd Ave & Stuart St |
| 10917 | W 32nd Ave & Tejon St |
| 10918 | W 32nd Ave & Teller St |
| 10919 | W 32nd Ave & Teller St |
| 10920 | W 32nd Ave & Webster St |
| 10921 | W 32nd Ave & Vrain St |
| 10922 | W 32nd Ave & Vrain St |
| 10923 | W 32nd Ave & Wadsworth Blvd |
| 10927 | W 32nd Ave & Yates St |
| 10928 | W 32nd Ave & Yates St |
| 10933 | W 32nd Ave & Zuni St |
| 10934 | W 32nd Ave & Zuni St |
| 10936 | Bruce Randolph Ave & Bellaire St |
| 10937 | Bruce Randolph Ave & Bellaire St |
| 10938 | Bruce Randolph Ave & Cherry St |
| 10939 | Bruce Randolph Ave & Cherry St |
| 10940 | Bruce Randolph Ave & Clayton St |
| 10941 | Bruce Randolph Ave & Colorado Blvd |
| 10942 | Bruce Randolph Ave & Colorado Blvd |
| 10943 | Bruce Randolph Ave & Elizabeth St |
| 10944 | Bruce Randolph Ave & Fillmore St |
| 10945 | Bruce Randolph Ave & Fillmore St |
| 10946 | 34th Ave & Forest St |
| 10947 | Bruce Randolph Ave & Franklin St |
| 10948 | Bruce Randolph Ave & Franklin St |
| 10949 | Bruce Randolph Ave & Jackson St |
| 10950 | Bruce Randolph Ave & Jackson St |
| 10951 | Bruce Randolph Ave & Madison St |
| 10952 | Bruce Randolph Ave & Lafayette St |
| 10953 | Bruce Randolph Ave & Marion St |
| 10954 | Bruce Randolph Ave & Madison St |
| 10955 | Bruce Randolph Ave & Race St |
| 10956 | Bruce Randolph Ave & Race St |
| 10957 | Bruce Randolph Ave & Steele St |
| 10958 | Bruce Randolph Ave & Steele St |
| 10959 | Bruce Randolph Ave & Williams St |
| 10960 | Bruce Randolph Ave & Williams St |
| 10961 | Bruce Randolph Ave & York St |
| 10962 | Bruce Randolph Ave & York St |
| 10963 | 35th Ave & Elm St |
| 10965 | 35th Ave & Forest St |
| 10966 | 35th Ave & Glencoe St |
| 10967 | W 38th Ave & Alcott St |
| 10968 | W 38th Ave & Alcott St |
| 10969 | W 38th Ave & Allison St |
| 10970 | W 38th Ave & Allison St |
| 10974 | W 38th Ave & Brentwood St |
| 10975 | W 38th Ave & Brentwood St |
| 10978 | W 38th Ave & Clay St |
| 10979 | W 38th Ave & Depew St |
| 10980 | W 38th Ave & Depew St |
| 10981 | W 38th Ave & Dover St |
| 10982 | W 38th Ave & Dudley St |
| 10984 | 8900 Block W 38th Ave |
| 10985 | 8900 Block W 38th Ave |
| 10987 | W 38th Ave & Federal Blvd |
| 10988 | W 38th Ave & Federal Blvd |
| 10991 | W 38th Ave & Harlan St |
| 10992 | W 38th Ave & Harlan St |
| 10993 | W 38th Ave & High Ct |
| 10994 | W 38th Ave & High Ct |
| 10995 | W 38th Ave & Holland St |
| 10996 | W 38th Ave & Holland St |
| 10998 | W 38th Ave & Independence Ct |
| 10999 | W 38th Ave & Independence St |
| 11000 | W 38th Ave & Irving St |
| 11001 | W 38th Ave & Irving St |
| 11005 | W 38th Ave & Kendall St |
| 11006 | W 38th Ave & Kendall St |
| 11007 | W 38th Ave & Kipling St |
| 11011 | W 38th Ave & Kalamath St |
| 11012 | W 38th Ave & Lowell Blvd |
| 11013 | W 38th Ave & Lowell Blvd |
| 11015 | W 38th Ave & Marshall St |
| 11016 | W 38th Ave & Miller St |
| 11017 | W 38th Ave & Miller St |
| 11020 | W 38th Ave & Navajo St |
| 11021 | W 38th Ave & Navajo St |
| 11023 | W 38th Ave & Nelson St |
| 11024 | W 38th Ave & Nelson St |
| 11025 | W 38th Ave & Newland St |
| 11032 | W 38th Ave & Owens St |
| 11033 | W 38th Ave & Parfet St |
| 11034 | W 38th Ave & Quivas St |
| 11035 | W 38th Ave & Quivas St |
| 11036 | W 38th Ave & Perry St |
| 11037 | W 38th Ave & Perry St |
| 11038 | W 38th Ave & Pierce St |
| 11039 | W 38th Ave & Pierce St |
| 11040 | W 38th Ave & Quail St |
| 11041 | W 38th Ave & Quail St |
| 11043 | W 38th Ave & Routt St |
| 11044 | W 38th Ave & Routt St |
| 11045 | W 38th Ave & Sheridan Blvd |
| 11046 | W 38th Ave & Sheridan Blvd |
| 11047 | W 38th Ave & Swadley St |
| 11048 | W 38th Ave & Simmsct |
| 11049 | W 38th Ave & Tejon St |
| 11050 | W 38th Ave & Tennyson St |
| 11051 | W 38th Ave & Tennyson St |
| 11053 | W 38th Ave & Union Ct |
| 11054 | W 38th Ave & Union Ct |
| 11055 | W 38th Ave & Wadsworth Blvd |
| 11056 | W 38th Ave & Wadsworth Blvd |
| 11057 | W 38th Ave & Vance St |
| 11058 | W 38th Ave & Wright St |
| 11059 | W 38th Ave & Ward Rd |
| 11060 | W 38th Ave & Wolff St |
| 11061 | W 38th Ave & Wolff St |
| 11063 | W 38th Ave & Zuni St |
| 11067 | 38th St & Arkins Ct |
| 11068 | 38th St & Brighton Blvd |
| 11069 | 38th St & Brighton Blvd |
| 11070 | 38th St & Chestnut Pl |
| 11076 | 3rd Ave & Coffman St |
| 11080 | 3rd Ave & Terry St |
| 11090 | 40th Ave & Columbine St |
| 11091 | 40th Ave & Milwaukee St |
| 11092 | 40th Ave & Fillmore St |
| 11094 | 3600 Block 40th Ave |
| 11098 | 40th Ave & Steele St |
| 11100 | 40th Ave & Steele St |
| 11101 | 40th Ave & Williams St |
| 11103 | York St & 40th Ave |
| 11104 | 40th Ave & York St |
| 11111 | W 44th Ave & Ammons St |
| 11112 | W 44th Ave & Brentwood St |
| 11113 | W 44th Ave & Bryant St |
| 11114 | W 44th Ave & Bryant St |
| 11115 | W 44th Ave & Chase St |
| 11117 | W 44th Ave & Cody St |
| 11118 | W 44th Ave & Cody St |
| 11119 | W 44th Ave & Depew St |
| 11124 | W 44th Ave & Eaton St |
| 11128 | W 44th Ave & Elm Ct |
| 11129 | W 44th Ave & Elm Ct |
| 11130 | W 44th Ave & Everett Dr |
| 11131 | W 44th Ave & Everett St |
| 11132 | W 44th Ave & Federal Blvd |
| 11133 | W 44th Ave & Federal Blvd |
| 11134 | W 44th Ave & Fenton St |
| 11135 | W 44th Ave & Field St |
| 11136 | W 44th Ave & Field St |
| 11138 | W 44th Ave & Garrison St |
| 11139 | W 44th Ave & Garrison St |
| 11141 | W 44th Ave & Harlan St |
| 11143 | W 44th Ave & Hooker St |
| 11144 | W 44th Ave & Hooker St |
| 11145 | W 44th Ave & Hoyt Ct |
| 11146 | W 44th Ave & Independence St |
| 11149 | W 44th Ave & Jay St |
| 11150 | W 44th Ave & Jay St |
| 11153 | W 44th Ave & Kipling St |
| 11154 | W 44th Ave & Kipling St |
| 11155 | W 44th Ave & Knox Ct |
| 11156 | W 44th Ave & Knox Ct |
| 11157 | W 44th Ave & Lamar St |
| 11158 | W 44th Ave & Lamar St |
| 11159 | W 44th Ave & Meade St |
| 11162 | W 44th Ave & Meade St |
| 11163 | W 44th Ave & Miller St |
| 11164 | W 44th Ave & Miller St |
| 11167 | W 44th Ave & Oak St |
| 11168 | W 44th Ave & Owens St |
| 11170 | W 44th Ave & Perry St |
| 11171 | W 44th Ave & Perry St |
| 11172 | W 44th Ave & Pierce St |
| 11173 | W 44th Ave & Pierce St |
| 11174 | W 44th Ave & Pierson St |
| 11175 | W 44th Ave & Pierson St |
| 11176 | W 44th Ave & Robb St |
| 11177 | W 44th Ave & Robb St |
| 11180 | W 44th Ave & Saulsbury St |
| 11181 | W 44th Ave & Saulsbury St |
| 11182 | W 44th Ave & Sheridan Blvd |
| 11183 | W 44th Ave & Sheridan Blvd |
| 11184 | W 44th Ave & Tabor St |
| 11185 | W 44th Ave & Tabor St |
| 11186 | W 44th Ave & Tejon St |
| 11187 | W 44th Ave & Tennyson St |
| 11188 | W 44th Ave & Tennyson St |
| 11189 | W 44th Ave & Van Gordon St |
| 11191 | W 44th Ave & Vance St |
| 11193 | W 44th Ave & Vrain St |
| 11194 | W 44th Ave & Vrain St |
| 11195 | W 44th Ave & Wadsworth Blvd |
| 11196 | W 44th Ave & Wadsworth Blvd Farside |
| 11197 | W 44th Ave & Ward Rd |
| 11199 | W 44th Ave & Wyandot St |
| 11200 | W 44th Ave & Wyandot St |
| 11201 | W 44th Ave & Xavier St |
| 11202 | W 44th Ave & Xavier St |
| 11203 | W 44th Ave & Yarrow St |
| 11204 | W 44th Ave & Yarrow St |
| 11224 | W 46th Ave & Lipan St |
| 11225 | W 46th Ave & Pecos St |
| 11231 | 47th Ave & Havana St |
| 11232 | 47th Ave & Havana St |
| 11235 | 47th Ave & Ironton St |
| 11236 | 47th Ave & Ironton St |
| 11237 | 47th Ave & Joliet St |
| 11238 | 47th Ave & Joliet St |
| 11241 | 47th Ave & Lima St |
| 11242 | 47th Ave & Lima St |
| 11245 | 47th Ave & Moline St |
| 11246 | 47th Ave & Moline St |
| 11248 | 47th Ave & Nome St |
| 11249 | 47th Ave & Nome St |
| 11250 | 47th Ave & Oakland St |
| 11251 | 47th Ave & Oakland St |
| 11252 | 47th Ave & Paris St |
| 11253 | 47th Ave & Paris St |
| 11261 | 47th Ave & York St |
| 11265 | W 48th Ave & Chase St |
| 11266 | W 48th Ave & Chase St |
| 11267 | 4400 Block 48th Ave |
| 11268 | 4400 Block 48th Ave |
| 11269 | 48th Ave & Clayton St |
| 11270 | 48th Ave & Clayton St |
| 11271 | 48th Ave & Claude Ct |
| 11272 | 48th Ave & Colorado Blvd East Frontage Rd |
| 11275 | 48th Ave & Colorado Blvd East Frontage Rd |
| 11276 | 48th Ave & Columbine St |
| 11277 | 48th Ave & Columbine St |
| 11278 | 48th Ave & Dahlia St |
| 11279 | 48th Ave & Dahlia St |
| 11282 | 48th Ave & Forest St |
| 11283 | 48th Ave & Forest St |
| 11284 | W 48th Ave & Golden Ct |
| 11286 | 48th Ave & Holly St |
| 11287 | 48th Ave & Holly St |
| 11288 | 48th Ave & Ivy St |
| 11289 | 48th Ave & Ivy St |
| 11290 | 48th Ave & Jackson St |
| 11291 | 48th Ave & Jackson St |
| 11296 | W 48th Ave & Sheridan Blvd |
| 11297 | 48th Ave & Saint Paul St |
| 11298 | 48th Ave & Saint Paul St |
| 11302 | 48th Ave & York St |
| 11326 | W 50th Ave & Beach Ct |
| 11327 | W 50th Ave & Beach Ct |
| 11328 | W 50th Ave & Clay St |
| 11329 | W 50th Ave & Clay St |
| 11330 | W 50th Ave & Elm Ct |
| 11331 | W 50th Ave & Elm Ct |
| 11332 | W 50th Ave & Federal Blvd |
| 11333 | W 50th Ave & Federal Blvd |
| 11334 | W 50th Ave & Irving St |
| 11335 | Regis Blvd & Irving St |
| 11336 | W 50th Ave & Knox Ct |
| 11337 | W 50th Ave & Knox Ct |
| 11338 | 50th Ave & Locust St |
| 11339 | 50th Ave & Locust St |
| 11340 | W 50th Ave & Lowell Blvd |
| 11341 | W 50th Ave & Lowell Blvd |
| 11342 | 50th Ave & Niagara St |
| 11343 | 50th Ave & Newport St |
| 11344 | W 50th Ave & Osceola St |
| 11345 | W 50th Ave & Osceola St |
| 11346 | 50th Ave & Pontiac St |
| 11347 | W 50th Ave & Quitman St |
| 11348 | W 50th Ave & Quitman St |
| 11350 | W 50th Ave & Tennyson St |
| 11351 | W 50th Ave & Tennyson St |
| 11355 | 51st Ave & Broadway |
| 11357 | 51st Ave & Lincoln St |
| 11362 | 51st Ave & Ursula Way |
| 11371 | W 52nd Ave & Clear Creek Dr |
| 11372 | W 52nd Ave & Clear Creek Dr |
| 11378 | W 52nd Ave & Eaton St |
| 11379 | W 52nd Ave & Gray St |
| 11380 | W 52nd Ave & Marshall St |
| 11381 | W 52nd Ave & Sheridan Blvd |
| 11382 | W 52nd Ave & Benton St |
| 11383 | 52nd Ave & Steele St |
| 11384 | W 52nd Ave & Tennyson St |
| 11385 | 4700 Block W 52nd Ave |
| 11386 | 4700 Block W 52nd Ave |
| 11407 | 55th St & Central Ave |
| 11408 | 55th St & Valmont Rd |
| 11413 | 56th Ave & Holly St |
| 11415 | 5800 Block 56th Ave |
| 11416 | 5800 Block 56th Ave |
| 11417 | 56th Ave & Leyden St |
| 11418 | 56th Ave & Locust St |
| 11426 | Logan Ct & 57th Ave |
| 11427 | Logan Ct & 57th Ave |
| 11432 | 9800 Block W 58th Ave |
| 11433 | W 58th Ave & Kipling St |
| 11435 | W 58th Ave & Miller St |
| 11436 | W 58th Ave & Miller St |
| 11437 | W 58th Ave & Oak St |
| 11438 | W 58th Ave & Oak St |
| 11439 | W 58th Ave & Quail St |
| 11440 | W 58th Ave & Quail St |
| 11442 | W 58th Ave & Simms St |
| 11443 | W 58th Ave & Simms St |
| 11444 | W 58th Ave & Urban St |
| 11445 | W 58th Ave & Urban St |
| 11447 | W 58th Ave & Ward Rd |
| 11454 | 6th Ave & Corona St |
| 11488 | 60th Ave & Dahlia St |
| 11489 | 60th Ave & Dahlia St |
| 11490 | 60th Ave & Glencoe St |
| 11491 | 60th Ave & Hudson St |
| 11492 | 60th Ave & Hudson St |
| 11500 | W 64th Ave & Quail St |
| 11501 | W 64th Ave & Quail St |
| 11502 | W 64th Ave & Simms St |
| 11503 | W 64th Ave & Simms St |
| 11506 | W 64th Ave & Union St |
| 11507 | W 64th Ave & Union St |
| 11508 | W 64th Ave & Ward Rd |
| 11513 | 69th Ave & Ivy St |
| 11514 | 69th Ave & Ivy St |
| 11515 | 69th Ave & Krameria St |
| 11516 | 69th Ave & Krameria St |
| 11517 | 69th Ave & Monaco St |
| 11519 | 6th Ave & Adams St |
| 11524 | 6th Ave & Birch St |
| 11525 | 6th Ave & Clermont Pkwy |
| 11527 | 6th Ave & Clayton St |
| 11532 | 6th Ave & Colorado Blvd |
| 11533 | 6th Ave & Dayton St |
| 11534 | 6th Ave & Dayton St |
| 11536 | 6th Ave & Del Mar Cir W |
| 11540 | 6th Ave & Dexter St |
| 11541 | 6th Ave & Elm St |
| 11542 | 6th Ave & Elm St |
| 11547 | 6th Ave & Fulton St |
| 11548 | 6th Ave & Fulton St |
| 11549 | 6th Ave & Glencoe St |
| 11550 | 6th Ave & Glencoe St |
| 11552 | 6th Ave & Havana St |
| 11553 | 6th Ave & Havana St |
| 11554 | 6th Ave & Holly St |
| 11555 | 6th Ave & Holly St |
| 11556 | 6th Ave & Ivy Ln |
| 11558 | 6th Ave & Jackson St |
| 11559 | 6th Ave & Jersey St |
| 11560 | 6th Ave & Josephine St |
| 11561 | 6th Ave & Kenton St |
| 11562 | 6th Ave & Kenton St |
| 11566 | 6th Ave & Krameria St |
| 11567 | 6th Ave & Krameria St |
| 11568 | 6th Ave & Lafayette St |
| 11569 | 6th Ave & Milwaukee St |
| 11570 | 6th Ave & Moline St |
| 11571 | 6th Ave & Moline St |
| 11572 | 6th Ave & Monaco Pkwy |
| 11573 | 6th Ave & Monaco Pkwy |
| 11576 | 6th Ave & Monroe St |
| 11580 | 6th Ave & Olive St |
| 11581 | 6th Ave & Olive St |
| 11583 | 6th Ave & Pennsylvania St |
| 11585 | 6th Ave & Peoria St |
| 11589 | 6th Ave & Quebec St |
| 11602 | 6th Ave & Gaylord St |
| 11603 | 6th Ave & Washington St |
| 11604 | 6th Ave & Williams St |
| 11614 | 10200 Block W 6th Ave North Frontage Rd |
| 11615 | 10200 Block W 6th Ave North Frontage Rd |
| 11616 | W 6th Ave North Frontage Rd & Kipling St |
| 11617 | W 6th Ave North Frontage Rd & Miller Ct |
| 11618 | W 6th Ave North Frontage Rd & Miller Ct |
| 11623 | W 70th Ave & Broadway |
| 11626 | W 70th Ave & Elati St |
| 11627 | W 70th Ave & Huron St |
| 11628 | W 70th Ave & Huron St |
| 11629 | W 70th Ave & Jennie Dr |
| 11630 | W 70th Ave & Mariposa St |
| 11631 | W 70th Ave & Mariposa St |
| 11632 | 70th Ave & Monaco St |
| 11633 | 70th Ave & Monaco St |
| 11634 | 70th Ave & Niagara St |
| 11636 | W 70th Ave & Pecos St |
| 11638 | 70th Ave & Poplar St |
| 11640 | W 70th Ave & Santa Fe Dr |
| 11643 | W 71st Ave & Grove St |
| 11648 | W 72nd Ave & Alcott St |
| 11649 | W 72nd Ave & Berthoud St |
| 11651 | 72nd Ave & Brighton Rd |
| 11652 | W 72nd Ave & Clay St |
| 11653 | 72nd Ave & Clermont St |
| 11654 | 72nd Ave & Clermont St |
| 11656 | 72nd Ave & Dahlia St |
| 11657 | 72nd Ave & Dahlia St |
| 11658 | W 72nd Ave & Depew St |
| 11659 | W 72nd Ave & Depew St |
| 11660 | W 72nd Ave & Eliot Cir |
| 11662 | W 72nd Ave & Federal Blvd |
| 11663 | W 72nd Ave & Federal Blvd |
| 11664 | W 72nd Ave & Ingalls St |
| 11665 | W 72nd Ave & Ingalls St |
| 11667 | W 72nd Ave & Irving St |
| 11668 | 72nd Ave & Ivanhoe St |
| 11669 | 72nd Ave & Ivanhoe St |
| 11671 | 72nd Ave & Kearney St |
| 11673 | 72nd Ave & Monaco St |
| 11674 | W 72nd Ave & Lowell Blvd |
| 11675 | W 72nd Ave & Lowell Blvd |
| 11676 | 72nd Ave & Magnolia St |
| 11677 | W 72nd Ave & Newton St |
| 11678 | W 72nd Ave & Newton St |
| 11679 | 72nd Ave & Niagara St |
| 11681 | 72nd Ave & Olive St |
| 11682 | 72nd Ave & Olive St |
| 11683 | W 72nd Ave & Pecos St |
| 11687 | W 72nd Ave & Raleigh St |
| 11688 | W 72nd Ave & Raritan St |
| 11689 | W 72nd Ave & Raritan St |
| 11690 | W 72nd Ave & Ruth Way |
| 11691 | W 72nd Ave & Ruth Way |
| 11692 | W 72nd Ave & Sheridan Blvd |
| 11693 | W 72nd Ave & Sheridan Blvd |
| 11698 | W 72nd Ave & Utica St |
| 11699 | W 72nd Ave & Utica St |
| 11700 | W 72nd Ave & Xavier St |
| 11701 | W 72nd Ave & Xavier St |
| 11721 | W 7th Ave & Galapago St |
| 11723 | W 7th Ave & Santa Fe Dr |
| 11780 | W 84th Ave & Conifer Rd |
| 11781 | W 84th Ave & Fox St |
| 11785 | W 84th Ave & Huron St |
| 11800 | W 88th Ave & Harlan St |
| 11802 | W 88th Ave & W 87th Dr |
| 11803 | W 88th Ave & W 87th Dr |
| 11804 | W 88th Ave & Benton St |
| 11805 | W 88th Ave & Benton St |
| 11806 | 88th Ave & Corona St |
| 11807 | 88th Ave & Corona St |
| 11808 | W 88th Ave & Dover St |
| 11809 | 88th Ave & Downing St |
| 11810 | 88th Ave & Downing St |
| 11811 | W 88th Ave & Field St |
| 11812 | W 88th Ave & Field St |
| 11814 | 88th Ave & Grant St |
| 11815 | W 88th Ave & Harlan St |
| 11816 | 88th Ave & Hoffman Way |
| 11817 | 88th Ave & Hoffman Way |
| 11818 | W 88th Ave & Lamar Dr |
| 11819 | W 88th Ave & Lamar Dr |
| 11820 | 88th Ave & McElwain Blvd |
| 11821 | W 88th Ave & Pierce St |
| 11822 | W 88th Ave & Pierce St |
| 11823 | 88th Ave & Poze Blvd |
| 11824 | W 88th Ave & Teller St |
| 11825 | W 88th Ave & Teller St |
| 11826 | W 88th Ave & Wadsworth Blvd |
| 11827 | W 88th Ave & Wadsworth Blvd |
| 11828 | 88th Ave & Washington St |
| 11829 | W 88th Ave & Yukon St |
| 11830 | 8th Ave & Colorado Blvd |
| 11840 | 8th Ave & Cook St |
| 11841 | W 8th Ave & Decatur St |
| 11842 | 8th Ave & Detroit St |
| 11844 | 8th Ave & Downing St |
| 11854 | 8th Ave & Garfield St |
| 11856 | 8th Ave & High St |
| 11859 | 8th Ave & Humboldt St |
| 11861 | 8th Ave & Josephine St |
| 11862 | 8th Ave & Logan St |
| 11864 | W 8th Ave & Parfet St |
| 11865 | W 8th Ave & Quail St |
| 11866 | W 8th Ave & Quail St |
| 11867 | W 8th Ave & Simms St |
| 11869 | 8th Ave & Saint Paul St |
| 11873 | 8th Ave & Washington St |
| 11896 | 9th Ave & Clermont St |
| 11902 | 9th Ave & Dexter St |
| 11903 | 9th Ave & Dahlia St |
| 11907 | 9th Ave & Fairfax St |
| 11908 | 9th Ave & Fairfax St |
| 11911 | 9th Ave & Grape St |
| 11912 | 9th Ave & Grape St |
| 11916 | 5700 Block 9th Ave |
| 11926 | W 9th Ave & Vrain St |
| 11935 | Arapahoe Community College |
| 11946 | 8600 Block Alameda Ave |
| 11948 | 8600 Block Alameda Ave |
| 11950 | Alameda Ave & Alameda Dr |
| 11952 | W Alameda Ave & S Ammons St |
| 11954 | W Alameda Ave & S Bannock St |
| 11957 | W Alameda Ave & S Broadway |
| 11958 | W Alameda Ave & S Broadway |
| 11959 | W Alameda Ave & S Bryant St |
| 11960 | W Alameda Ave & S Carr St |
| 11961 | W Alameda Ave & S Carr St |
| 11964 | Alameda Ave & S Chambers Rd |
| 11968 | W Alameda Ave & S Clay St |
| 11969 | W Alameda Ave & S Clay St |
| 11970 | Alameda Ave & S Clinton St |
| 11971 | Alameda Ave & S Clinton St |
| 11973 | Alameda Ave & S Colorado Blvd Farside |
| 11974 | Alameda Ave & S Colorado Blvd |
| 11976 | Alameda Ave & S Dahlia St |
| 11977 | Alameda Ave & S Dahlia St |
| 11978 | Alameda Ave & S Dayton St |
| 11979 | W Alameda Ave & S Depew St |
| 11980 | W Alameda Ave & S Depew St |
| 11981 | Alameda Ave & S Downing St |
| 11982 | Alameda Ave & S Downing St |
| 11985 | Alameda Ave & S Emerson St |
| 11986 | Alameda Ave & S Emerson St |
| 11987 | W Alameda Ave & S Estes St |
| 11988 | W Alameda Ave & S Estes St |
| 11989 | Alameda Ave & Fairmount Dr |
| 11990 | Alameda Ave & Fairmount Dr |
| 11991 | W Alameda Ave & S Federal Blvd |
| 11992 | W Alameda Ave & S Federal Blvd |
| 11993 | Alameda Ave & S Forest St |
| 11994 | Alameda Ave & S Forest St |
| 11996 | Alameda Ave & S Galena Way |
| 11997 | Alameda Ave & S Galena Way |
| 11999 | W Alameda Ave & S Garrison St |
| 12000 | W Alameda Ave & S Garrison St |
| 12004 | W Alameda Ave & S Harlan St |
| 12005 | W Alameda Ave & S Harlan St |
| 12008 | Alameda Ave & S Havana St |
| 12011 | Alameda Ave & S Holly St |
| 12012 | Alameda Ave & S Holly St |
| 12013 | W Alameda Ave & S Hooker St |
| 12015 | W Alameda Ave & S Hoyt St |
| 12016 | W Alameda Ave & S Hoyt St |
| 12023 | W Alameda Ave & S Kalamath St |
| 12024 | Alameda Ave & S Kearney St |
| 12025 | Alameda Ave & S Kearney St |
| 12026 | W Alameda Ave & S Kipling St |
| 12029 | W Alameda Ave & S Knox Ct |
| 12030 | W Alameda Ave & S Knox Ct |
| 12031 | W Alameda Ave & S Lamar St |
| 12032 | W Alameda Ave & S Lamar St |
| 12033 | Alameda Ave & S Lansing St |
| 12034 | Alameda Ave & Leetsdale Dr |
| 12035 | Alameda Ave & Leetsdale Dr |
| 12038 | Alameda Ave & S Sherman St |
| 12039 | W Alameda Ave & S Lipan St |
| 12040 | W Alameda Ave & S Lipan St |
| 12042 | W Alameda Ave & S Meade St |
| 12043 | W Alameda Ave & S Meade St |
| 12044 | Alameda Ave & S Moline St |
| 12045 | Alameda Ave & S Moline St |
| 12046 | Alameda Ave & S Monaco Pkwy |
| 12047 | Alameda Ave & S Monaco Pkwy |
| 12048 | Alameda Ave & S Monroe St |
| 12049 | W Alameda Ave & S Moore St |
| 12050 | W Alameda Ave & S Moore St |
| 12051 | Alameda Ave & S Niagara St |
| 12052 | Alameda Ave & S Niagara St |
| 12053 | Alameda Ave & S Nome St |
| 12054 | Alameda Ave & S Nome St |
| 12055 | W Alameda Ave & S Oak St |
| 12056 | W Alameda Ave & S Oak St |
| 12057 | Alameda Ave & S Olive Way |
| 12058 | Alameda Ave & S Olive Way |
| 12061 | Alameda Ave & S Pearl St |
| 12062 | Alameda Ave & S Pearl St |
| 12063 | W Alameda Ave & S Pecos St |
| 12064 | W Alameda Ave & S Pecos St |
| 12065 | Alameda Ave & S Peoria St |
| 12066 | Alameda Ave & S Peoria St |
| 12067 | W Alameda Ave & S Pierce St |
| 12068 | W Alameda Ave & S Pierson St |
| 12069 | Alameda Ave & S Potomac St |
| 12070 | Alameda Ave & S Potomac St |
| 12072 | W Alameda Ave & S Quail St |
| 12074 | Alameda Ave & S Quebec St |
| 12075 | Alameda Ave & S Quebec St |
| 12076 | W Alameda Ave & S Quitman St |
| 12079 | W Alameda Ave & S Pierce St |
| 12080 | W Alameda Ave & S Robb Way |
| 12081 | W Alameda Ave & S Routt St |
| 12082 | Alameda Ave & S Abilene St |
| 12084 | W Alameda Ave & S Kalamath St |
| 12085 | W Alameda Ave & S Sheridan Blvd |
| 12086 | W Alameda Ave & S Sheridan Blvd |
| 12087 | W Alameda Ave & S Stuart St |
| 12088 | W Alameda Ave & S Stuart St |
| 12089 | W Alameda Ave & S Swadley St |
| 12091 | W Alameda Ave & S Taft St |
| 12092 | W Alameda Ave & S Tejon St |
| 12093 | W Alameda Ave & S Tejon St |
| 12094 | W Alameda Ave & S Teller St |
| 12098 | W Alameda Ave & S Saulsbury St |
| 12099 | Alameda Ave & S Troy St |
| 12100 | Alameda Ave & S Troy St |
| 12101 | W Alameda Ave & S Union Blvd |
| 12104 | Alameda Ave & S Revere St |
| 12105 | Alameda Ave & S Ursula Way |
| 12106 | W Alameda Ave & S Utica St |
| 12107 | W Alameda Ave & S Winona Ct |
| 12109 | W Alameda Ave & S Wadsworth Blvd |
| 12113 | Alameda Ave & S Xapary St |
| 12114 | Alameda Ave & S Xapary St |
| 12115 | W Alameda Ave & S Xavier St |
| 12116 | W Alameda Ave & S Xavier St |
| 12118 | W Alameda Ave & S Yuma St |
| 12119 | W Alameda Ave & S Yuma St |
| 12153 | Albrook Dr & Abilene St |
| 12154 | Albrook Dr & Abilene St |
| 12155 | Albrook Dr & Crown Blvd |
| 12156 | Albrook Dr & Tulsa Ct |
| 12174 | Alpine St & E Mountain View Ave |
| 12176 | Alpine St & Verdant Cir |
| 12177 | Alpine St & Highland Dr |
| 12182 | S Alton Way & Windsor Gardens Lot 12 |
| 12183 | S Alton Way & Windsor Gardens Lot 13 |
| 12184 | S Alton Way & Windsor Gardens Lot 14 |
| 12185 | S Alton Way & Windsor Gardens Lot 15 |
| 12186 | S Alton Way & Windsor Gardens Lot 18 |
| 12187 | S Alton Way & S Clinton St |
| 12188 | S Alton Way & Windsor Gardens Lot 8 |
| 12189 | S Alton Way & Windsor Gardens Lot 9 |
| 12190 | S Alton Way & S Clinton St |
| 12196 | Andrews Dr & Titan Ct |
| 12201 | Arapahoe Ave & 16th St |
| 12202 | Arapahoe Ave & 17th St |
| 12203 | Arapahoe Ave & 19th St |
| 12204 | Arapahoe Ave & 19th St |
| 12205 | Arapahoe Ave & 21st St |
| 12206 | Arapahoe Ave & 21st St |
| 12207 | Arapahoe Ave & 23rd St |
| 12208 | Arapahoe Ave & Mcguckin Way |
| 12209 | Arapahoe Ave & 29th St |
| 12212 | Arapahoe Ave & 29th St |
| 12214 | Arapahoe Ave & 30th St |
| 12215 | Arapahoe Ave & 30th St |
| 12216 | Arapahoe Ave & 33rd St |
| 12217 | Arapahoe Ave & 33rd St |
| 12219 | Arapahoe Ave & 48th St |
| 12220 | Arapahoe Ave & 48th St |
| 12221 | Arapahoe Ave & 55th St |
| 12222 | Arapahoe Ave & 55th St |
| 12223 | Arapahoe Ave & 63rd St |
| 12225 | 6400 Block Arapahoe Rd |
| 12229 | Arapahoe Ave & 28th St |
| 12231 | Arapahoe Ave & Cherryvale Rd |
| 12232 | Arapahoe Ave & Cherryvale Rd |
| 12233 | Arapahoe Ave & Commerce St |
| 12235 | Arapahoe Ave & Eisenhower Dr |
| 12236 | 5700 Block Arapahoe Ave |
| 12237 | 5700 Block Arapahoe Ave |
| 12238 | Arapahoe Ave & MacArthur Dr |
| 12239 | Arapahoe Ave & MacArthur Dr |
| 12240 | Arapahoe Ave & 38th St |
| 12241 | Arapahoe Ave & Marine St |
| 12243 | Arapahoe Ave & Old Tale Rd |
| 12244 | Arapahoe Ave & Old Tale Rd |
| 12246 | Arapahoe Rd & S Syracuse St |
| 12247 | Arapahoe Rd & S Adams Way |
| 12249 | Arapahoe Rd & S Broadway |
| 12250 | Arapahoe Rd & S Clayton St |
| 12251 | Arapahoe Rd & S Clayton St |
| 12252 | Arapahoe Rd & S Clermont St |
| 12253 | Arapahoe Rd & S Clermont St |
| 12254 | Arapahoe Rd & S Colorado Blvd |
| 12255 | Arapahoe Rd & S Albion Way |
| 12256 | Arapahoe Rd & S Dexter St |
| 12257 | Arapahoe Rd & S Dexter St |
| 12258 | Arapahoe Rd & S Downing Cir |
| 12260 | Arapahoe Rd & S Downing St |
| 12261 | Arapahoe Rd & Euclid Ave |
| 12262 | Arapahoe Rd & S Fairfax Way |
| 12263 | Arapahoe Rd & S Fairfax Way |
| 12264 | Arapahoe Rd & S Forest Way |
| 12265 | Arapahoe Rd & S Forest Way |
| 12266 | Arapahoe Rd & S Franklin St |
| 12268 | Arapahoe Rd & S Franklin St |
| 12269 | Arapahoe Rd & Briarwood Cir |
| 12270 | Arapahoe Rd & Heritage Pl S |
| 12271 | Arapahoe Rd & S High St |
| 12272 | Arapahoe Rd & S Holly St |
| 12273 | Arapahoe Rd & S Holly St |
| 12274 | Arapahoe Rd & Homestead Pkwy |
| 12275 | Arapahoe Rd & Homestead Pkwy |
| 12276 | Arapahoe Rd & S Kit Carson Cir |
| 12279 | Arapahoe Rd & S Kit Carson St |
| 12280 | Arapahoe Rd & S Krameria Way |
| 12281 | Arapahoe Rd & S Krameria Way |
| 12282 | Arapahoe Rd & S Lee Ct |
| 12283 | Arapahoe Rd & S Lee Ct |
| 12285 | Arapahoe Rd & S Logan St |
| 12286 | Arapahoe Rd & S Logan St |
| 12287 | Arapahoe Rd & S Pearl St |
| 12288 | Arapahoe Rd & S Pearl St |
| 12289 | Arapahoe Rd & S Quebec St |
| 12290 | Arapahoe Rd & S Quebec St |
| 12291 | Arapahoe Rd & S Uinta St |
| 12294 | Arapahoe Rd & S University Blvd |
| 12318 | Bannock St & W 11th Ave |
| 12319 | Bannock St & W 11th Ave |
| 12320 | Bannock St & W 13th Ave |
| 12323 | Bannock St & W 3rd Ave |
| 12324 | Bannock St & W 3rd Ave |
| 12325 | Bannock St & W 5th Ave |
| 12326 | Bannock St & W 5th Ave |
| 12327 | Bannock St & W 7th Ave |
| 12328 | Bannock St & W 9th Ave |
| 12331 | Bannock St. & 7th Ave |
| 12338 | Baseline Rd & Broadway |
| 12340 | Baseline Rd & 29th St |
| 12341 | Baseline Rd & 30th St |
| 12342 | Baseline Rd & 30th St |
| 12343 | Baseline Rd & 35th St |
| 12344 | Baseline Rd & 35th St |
| 12346 | Baseline Rd & 37th St |
| 12348 | Baseline Rd & Broadway |
| 12350 | 4800 Block Baseline Rd |
| 12351 | Baseline Rd & Inca Pkwy |
| 12352 | Baseline Rd & Inca Pkwy |
| 12354 | Baseline Rd & Meadowbrook Dr |
| 12355 | Baseline Rd & Meadowbrook Dr |
| 12357 | Baseline Rd & Mohawk Dr |
| 12358 | Baseline Rd & Mohawk Dr |
| 12359 | Batavia Dr & Genoa St |
| 12386 | Hover St & Belmont Dr |
| 12396 | Boulder St & 15th St |
| 12406 | W Bowles Ave & S Coventry Ln |
| 12408 | W Bowles Ave & S Federal Blvd |
| 12409 | W Bowles Ave & S Federal Blvd |
| 12412 | W Bowles Ave & Watson Ln |
| 12413 | W Bowles Ave & Bell Flower Dr |
| 12414 | W Bowles Ave & S Middlefield Rd |
| 12415 | W Bowles Ave & Lowell Way |
| 12417 | W Bowles Ave & Echostar |
| 12418 | W Bowles Ave & S Platte Canyon Rd |
| 12419 | W Bowles Ave & Echostar |
| 12420 | Brighton Blvd & 29th St |
| 12421 | Brighton Blvd & 31st St |
| 12422 | Brighton Blvd & 38th St |
| 12423 | 4100 Block Brighton Blvd |
| 12424 | 4100 Block Brighton Blvd |
| 12425 | Brighton Blvd & 43rd St |
| 12426 | Brighton Blvd & 43rd St |
| 12427 | Broadway & W 13th Ave |
| 12432 | Broadway & Euclid Ave |
| 12433 | Broadway & Euclid Ave |
| 12434 | Broadway & 20th St |
| 12437 | Broadway & 21st St |
| 12438 | 27th Way & Broadway PnR |
| 12439 | Broadway & 27th Way |
| 12441 | Broadway & 52nd Ave |
| 12442 | Broadway & 52nd Ave |
| 12443 | S Broadway & W Powers Ave |
| 12444 | S Broadway & Powers Ave |
| 12446 | Broadway & 58th Ave |
| 12448 | 5900 Block Broadway |
| 12449 | Broadway & 60th Pl |
| 12450 | Broadway & W 60th Pl |
| 12453 | 6300 Block Broadway |
| 12454 | Broadway & W 62nd Ave |
| 12457 | Broadway & W 64th Ave |
| 12458 | Broadway & 64th Ave |
| 12461 | Broadway & W 70th Ave |
| 12463 | Broadway & W 9th Ave |
| 12464 | S Broadway & W Alameda Ave |
| 12465 | Broadway & Alpine Ave |
| 12468 | S Broadway & Arapahoe Rd |
| 12469 | S Broadway & Arapahoe Rd |
| 12470 | Broadway & Canyon Blvd |
| 12471 | Broadway & Rayleigh Rd |
| 12473 | Broadway & Rayleigh Rd |
| 12475 | Broadway & Alpine Ave |
| 12478 | Broadway & Baseline Rd |
| 12479 | Broadway & Baseline Rd |
| 12480 | S Broadway & Bates Ave |
| 12481 | S Broadway & W Bates Ave |
| 12482 | S Broadway & Belleview Ave |
| 12483 | S Broadway & W Belleview Ave |
| 12484 | Broadway & Bowie Ct |
| 12485 | Broadway & Bowie Ct |
| 12486 | S Broadway & W Broadmoor Dr |
| 12487 | Broadway & Bronco Rd |
| 12489 | S Broadway & Caley Ave |
| 12490 | Broadway & Canyon Blvd |
| 12492 | Broadway & Cedar Ave |
| 12493 | Broadway & Cedar Ave |
| 12494 | S Broadway & W Centennial Ave |
| 12495 | S Broadway & Centennial Ave |
| 12497 | S Broadway & W Chenango Ave |
| 12498 | S Broadway & Chenango Ave |
| 12500 | S Broadway & Colorado Ave |
| 12501 | S Broadway & W Colorado Ave |
| 12503 | Broadway & Cragmore St |
| 12504 | Broadway & Cragmore St |
| 12505 | Broadway & Curtis St |
| 12507 | Broadway & Norwood Ave |
| 12508 | Broadway & Curtis St |
| 12509 | S Broadway & Dartmouth Ave |
| 12510 | S Broadway & Dartmouth Ave |
| 12511 | S Broadway & W Dartmouth Ave |
| 12512 | Broadway & Dartmouth PnR |
| 12513 | Broadway & Elder Ave |
| 12514 | Broadway & Elder Ave |
| 12516 | S Broadway & Evans Ave |
| 12517 | S Broadway & W Evans Ave |
| 12519 | S Broadway & W Exposition Ave |
| 12520 | S Broadway & Florida Ave |
| 12521 | S Broadway & W Florida Ave |
| 12522 | S Broadway & Eastman Ave |
| 12525 | Broadway & Forest Ave |
| 12526 | S Broadway & W Tennessee Ave |
| 12528 | Broadway & Grape Ave |
| 12529 | S Broadway & Hampden Ave |
| 12530 | S Broadway & W Hampden Ave |
| 12531 | S Broadway & Hanover Ave |
| 12532 | S Broadway & Harvard Ave |
| 12533 | S Broadway & W Harvard Ave |
| 12534 | Broadway & Grape Ave |
| 12535 | S Broadway & Iliff Ave |
| 12536 | S Broadway & W Iliff Ave |
| 12537 | S Broadway & Iowa Ave |
| 12538 | S Broadway & W Mexico Ave |
| 12539 | Broadway & Hawthorne Ave |
| 12540 | S Broadway & Jewell Ave |
| 12541 | S Broadway & W Jewell Ave |
| 12542 | Broadway & Iris Ave |
| 12543 | Broadway & Iris Ave |
| 12546 | S Broadway & Kenyon Ave |
| 12547 | S Broadway & W Kenyon Ave |
| 12548 | Broadway & Larimer St |
| 12549 | Broadway & Lawrence St |
| 12550 | Broadway & Lawrence St |
| 12551 | Broadway & Kalmia Ave |
| 12552 | S Broadway & Littleton Blvd |
| 12553 | S Broadway & W Littleton Blvd |
| 12554 | Broadway & Violet Ave |
| 12555 | S Broadway & Louisiana Ave |
| 12556 | S Broadway & W Louisiana Ave |
| 12557 | S Broadway & Mansfield Ave |
| 12558 | S Broadway & W Mansfield Ave |
| 12559 | Broadway & Mapleton Ave |
| 12562 | Broadway & Maxwell Ave |
| 12563 | S Broadway & Mississippi Ave |
| 12564 | S Broadway & W Mississippi Ave |
| 12569 | Broadway & Norwood Ave |
| 12571 | S Broadway & Orchard Rd |
| 12572 | S Broadway & Oxford Ave |
| 12573 | S Broadway & W Oxford Ave |
| 12574 | Broadway & College Ave |
| 12577 | Broadway & Poplar Ave |
| 12578 | Broadway & Poplar Ave |
| 12579 | Broadway & Portland Pl |
| 12580 | Broadway & Portland Pl |
| 12581 | Broadway & Quince Ave |
| 12582 | Broadway & Quince Ave |
| 12583 | S Broadway & Quincy Ave |
| 12584 | S Broadway & W Quincy Ave |
| 12585 | Broadway & Regent Dr |
| 12586 | S Broadway & W Ridge Rd |
| 12590 | Broadway & Spruce St |
| 12591 | Broadway & Spruce St |
| 12594 | S Broadway & Stanford Ave |
| 12595 | S Broadway & W Stanford Ave |
| 12596 | S Broadway & W Sterne Pkwy |
| 12597 | S Broadway & W Sterne Pkwy |
| 12599 | Broadway & Stout St |
| 12601 | Broadway & Sumac Ave |
| 12603 | S Broadway & Table Mesa Dr |
| 12604 | S Broadway & Table Mesa Dr |
| 12606 | S Broadway & Union Ave |
| 12607 | S Broadway & W Union Ave |
| 12608 | Broadway & University Ave |
| 12609 | Broadway & University Ave |
| 12612 | Broadway & Violet Ave |
| 12614 | Broadway & Walnut St |
| 12615 | S Broadway & Weaver Pl |
| 12616 | S Broadway & Yale Ave |
| 12617 | S Broadway & W Yale Ave |
| 12618 | Broadway & Yarmouth Ave |
| 12625 | Buchtel Blvd & S Colorado Blvd |
| 12643 | Buchtel Blvd & S University Blvd |
| 12644 | Buchtel Blvd & S University Blvd |
| 12645 | S Buckley Rd & Nassau Dr |
| 12646 | S Buckley Rd & Nassau Dr |
| 12647 | S Buckley Rd & Princeton Dr |
| 12648 | S Buckley Rd & Princeton Dr |
| 12651 | California St & 21st St |
| 12652 | California St & Park Ave West |
| 12653 | California St & 25th St |
| 12654 | California St & 27th St |
| 12656 | California St & 29th St |
| 12662 | Canyon Blvd & 11th St |
| 12663 | Canyon Blvd & 11th St |
| 12665 | Canyon Blvd & 28th St |
| 12667 | Canyon Blvd & 4th St |
| 12668 | Canyon Blvd & 6th St |
| 12669 | Canyon Blvd & 9th St |
| 12670 | Canyon Blvd & 9th St |
| 12672 | Canyon Blvd & Mcguckin Wy |
| 12680 | Front Range Community College |
| 12690 | Center Ave & S Alton Way |
| 12691 | Center Ave & Windsor Gardens Lot 20 |
| 12692 | Center Ave & S Clinton St |
| 12693 | Center Ave & S Dayton St |
| 12694 | Center Ave & Windsor Gardens Lot 17 |
| 12695 | Center Ave & Windsor Gardens Lot 20 |
| 12703 | Chambers Rd & 13th Ave |
| 12704 | Chambers Rd & Colfax Ave |
| 12705 | S Chambers Rd & Evans Ave |
| 12706 | S Chambers Rd & Evans Ave |
| 12707 | S Chambers Rd & Florida Ave |
| 12708 | S Chambers Rd & Florida Ave |
| 12710 | S Chambers Rd & Iliff Ave |
| 12711 | S Chambers Rd & Arizona Dr |
| 12712 | S Chambers Rd & Louisiana Ave |
| 12713 | S Chambers Rd & Mexico Ave |
| 12714 | S Chambers Rd & Mexico Ave |
| 12715 | S Chambers Rd & Mississippi Ave |
| 12738 | Cherokee St & W 13th Ave |
| 12739 | Cherokee St & W 14th Ave |
| 12740 | Cherokee St & W Irvington Pl |
| 12744 | Cherokee St & W Irvington Pl |
| 12752 | S Cherry St & Cherry Creek S Dr |
| 12753 | S Cherry St & Cherry Creek S Dr |
| 12754 | S Cherry St & Kentucky Ave |
| 12755 | S Cherry St & Kentucky Ave |
| 12756 | S Cherry St & Mississippi Ave |
| 12757 | S Cherry St & Mississippi Ave |
| 12759 | W Church Ave & S Curtice St |
| 12761 | W Church Ave & S Rapp St |
| 12762 | W Church Ave & S Nevada St |
| 12789 | S Clinton St & Alameda Ave |
| 12790 | S Clinton St & Center Ave |
| 12791 | S Clinton St & Windsor Gardens Lot 1 |
| 12792 | S Clinton St & Windsor Gardens Lot 2 |
| 12793 | S Clinton St & Windsor Gardens Lot 2 |
| 12840 | Colfax Ave & Cook St |
| 12841 | W Colfax Ave & Allison St |
| 12842 | W Colfax Ave & Allison St |
| 12843 | Colfax Ave & Beeler St |
| 12844 | Colfax Ave & Beeler St |
| 12845 | Colfax Ave & Bellaire St |
| 12846 | Colfax Ave & Bellaire St |
| 12847 | Colfax Ave & Billings St |
| 12848 | Colfax Ave & Billings St |
| 12849 | Colfax Ave & Broadway |
| 12850 | Colfax Ave & Broadway |
| 12851 | Colfax Ave & Airport Blvd |
| 12852 | Colfax Ave & Airport Blvd |
| 12853 | W Colfax Ave & Carr St |
| 12854 | W Colfax Ave & Carr St |
| 12855 | Colfax Ave & Chambers Rd |
| 12857 | Colfax Ave & Cherry St |
| 12858 | Colfax Ave & Cherry St |
| 12863 | W Colfax Ave & Cole Blvd |
| 12864 | Colfax Ave & Colorado Blvd |
| 12865 | Colfax Ave & Colorado Blvd |
| 12866 | Colfax Ave & Cook St |
| 12867 | Colfax Ave & Dayton St |
| 12868 | Colfax Ave & Dayton St |
| 12869 | Colfax Ave & Detroit St |
| 12872 | W Colfax Ave & Dudley St |
| 12873 | W Colfax Ave & Eaton St |
| 12874 | Colfax Ave & Elizabeth St |
| 12875 | Colfax Ave & Elm St |
| 12876 | Colfax Ave & Eudora St |
| 12877 | W Colfax Ave & Estes St |
| 12878 | Colfax Ave & Fillmore St |
| 12879 | Colfax Ave & Florence St |
| 12880 | Colfax Ave & Fulton St |
| 12882 | Colfax Ave & Glencoe St |
| 12885 | Colfax Ave & Garfield St |
| 12886 | Colfax Ave & Garfield St |
| 12887 | W Colfax Ave & Garrison St |
| 12888 | W Colfax Ave & Glen Moor Dr |
| 12891 | Colfax Ave & Grant St |
| 12892 | W Colfax Ave & Harlan St |
| 12893 | W Colfax Ave & Harlan St |
| 12894 | Colfax Ave & Havana St |
| 12895 | Colfax Ave & Havana St |
| 12898 | Colfax Ave & High St |
| 12899 | Colfax Ave & Hudson St |
| 12900 | Colfax Ave & Hudson St |
| 12901 | Colfax Ave & Idalia Ct |
| 12902 | W Colfax Ave & Independence St |
| 12903 | W Colfax Ave & Independence St |
| 12905 | W Colfax Ave & Irving St |
| 12906 | Colfax Ave & Ivy St |
| 12907 | Colfax Ave & Ivy St |
| 12908 | Colfax Ave & Jamaica St |
| 12909 | Colfax Ave & Jamaica St |
| 12913 | Colfax Ave & Josephine St |
| 12914 | W Colfax Ave & Kendall St |
| 12915 | W Colfax Ave & King St |
| 12916 | Colfax Ave & Kingston St |
| 12917 | Colfax Ave & Kingston St |
| 12918 | W Colfax Ave & Kipling St |
| 12920 | W Colfax Ave & Knox Ct |
| 12921 | Colfax Ave & Krameria St |
| 12922 | Colfax Ave & Krameria St |
| 12923 | W Colfax Ave & Lamar St |
| 12924 | Colfax Ave & Laredo St |
| 12925 | Colfax Ave & Laredo St |
| 12928 | W Colfax Ave & Meade St |
| 12929 | W Colfax Ave & Meade St |
| 12930 | W Colfax Ave & Miller St |
| 12931 | W Colfax Ave & Miller St |
| 12933 | Colfax Ave & Moline St |
| 12934 | Colfax Ave & Moline St |
| 12935 | Colfax Ave & Monaco Pkwy |
| 12936 | Colfax Ave & Monaco Pkwy |
| 12938 | Colfax Ave & Nome St |
| 12939 | Colfax Ave & Nome St |
| 12940 | Colfax Ave & Norfolk St |
| 12941 | Colfax Ave & Norfolk St |
| 12942 | W Colfax Ave & Normandy Rd |
| 12943 | W Colfax Ave & Meadow Sweet Rd |
| 12944 | W Colfax Ave & Oak St |
| 12948 | Colfax Ave & Oneida St |
| 12949 | Colfax Ave & Oneida St |
| 12954 | Colfax Ave & Peoria St |
| 12955 | Colfax Ave & Peoria St |
| 12956 | W Colfax Ave & Perry St |
| 12957 | W Colfax Ave & Pierce St |
| 12958 | W Colfax Ave & Pierce St |
| 12961 | W Colfax Ave & Quail St |
| 12963 | Colfax Ave & Quebec St |
| 12964 | Colfax Ave & Quebec St |
| 12965 | Colfax Ave & Roosevelt Way |
| 12966 | Colfax Ave & Roosevelt Way |
| 12970 | Colfax Ave & Sable Blvd |
| 12971 | Colfax Ave & Salida St |
| 12972 | Colfax Ave & Salida St |
| 12973 | Colfax Ave & Scranton St |
| 12974 | Colfax Ave & Scranton St |
| 12976 | W Colfax Ave & Sheridan Blvd |
| 12977 | W Colfax Ave & Sheridan Blvd |
| 12978 | Colfax Ave & Sherman St |
| 12979 | W Colfax Ave & Simms St |
| 12980 | W Colfax Ave & Simms St |
| 12983 | Colfax Ave & Syracuse St |
| 12984 | Colfax Ave & Syracuse St |
| 12987 | W Colfax Ave & Teller St |
| 12988 | W Colfax Ave & Teller St |
| 12989 | W Colfax Ave & Tennyson St |
| 12990 | W Colfax Ave & Tennyson St |
| 12991 | W Colfax Ave & Perry St |
| 12992 | W Colfax Ave & Tabor St |
| 12993 | W Colfax Ave & Union St |
| 12994 | Colfax Ave & Ursula St |
| 12995 | Colfax Ave & Aurora Ct |
| 12999 | Colfax Ave & Vaughn St |
| 13001 | W Colfax Ave & Viewpoint Rd |
| 13004 | W Colfax Ave & Wadsworth Blvd Farside |
| 13005 | W Colfax Ave & Wadsworth Blvd |
| 13006 | Colfax Ave & Willow St |
| 13007 | Colfax Ave & Willow St |
| 13008 | W Colfax Ave & Winona Ct |
| 13009 | W Colfax Ave & Winona Ct |
| 13012 | W Colfax Ave & Welch St |
| 13013 | Colfax Ave & Xanadu St |
| 13014 | Colfax Ave & Wheeling St |
| 13019 | Colfax Ave & Josephine St |
| 13020 | Colfax Ave & Yosemite St |
| 13021 | Colfax Ave & Yosemite St |
| 13022 | W Colfax Ave & Youngfield St |
| 13023 | W Colfax Ave & Youngfield St |
| 13029 | Collyer St & 17th Ave |
| 13031 | Collyer St & 19th Ave |
| 13032 | Collyer St & 19th Ave |
| 13034 | Collyer St & 21st Ave |
| 13047 | Colorado Blvd & 11th Ave |
| 13049 | Colorado Blvd & 11th Ave |
| 13050 | Colorado Blvd & 14th Ave |
| 13051 | Colorado Blvd & 13th Ave |
| 13053 | Colorado Blvd & 17th Ave |
| 13054 | Colorado Blvd & 17th Ave |
| 13055 | Colorado Blvd & 1st Ave |
| 13056 | Colorado Blvd & 1st Ave |
| 13057 | Colorado Blvd & 23rd Ave |
| 13058 | Colorado Blvd & 23rd Ave |
| 13059 | Colorado Blvd & 26th Ave |
| 13060 | Colorado Blvd & 26th Ave |
| 13061 | Colorado Blvd & 29th Ave |
| 13062 | Colorado Blvd & 29th Ave |
| 13063 | Colorado Blvd & Bruce Randolph Ave |
| 13064 | Colorado Blvd & Bruce Randolph Ave |
| 13065 | Colorado Blvd & 36th Ave |
| 13066 | Colorado Blvd & 36th Ave |
| 13069 | Colorado Blvd & 3rd Ave |
| 13070 | Colorado Blvd & 3rd Ave |
| 13071 | Colorado Blvd & 40th Ave |
| 13072 | Colorado Blvd & 40th Ave |
| 13073 | Colorado Blvd & 48th Ave |
| 13076 | Colorado Blvd & 6th Ave |
| 13077 | Colorado Blvd & 6th Ave |
| 13078 | Colorado Blvd & 71st Ave |
| 13079 | Colorado Blvd & 8th Ave |
| 13080 | Colorado Blvd & 8th Ave |
| 13081 | Colorado Blvd & 9th Ave |
| 13082 | Colorado Blvd & 9th Ave |
| 13083 | S Colorado Blvd & Alameda Ave Farside |
| 13084 | S Colorado Blvd & Alameda Ave Farside |
| 13085 | S Colorado Blvd & Amherst Ave |
| 13086 | S Colorado Blvd & Amherst Ave |
| 13088 | S Colorado Blvd & Bayaud Ave |
| 13089 | S Colorado Blvd & Bayaud Ave |
| 13092 | Colorado Blvd & Colfax Ave |
| 13093 | Colorado Blvd & Colfax Ave |
| 13100 | S Colorado Blvd & Dartmouth Ave |
| 13101 | S Colorado Blvd & Dartmouth Ave |
| 13104 | S Colorado Blvd & Dickinson Pl |
| 13110 | S Colorado Blvd & Evans Ave |
| 13111 | S Colorado Blvd & Evans Ave |
| 13114 | S Colorado Blvd & Exposition Ave |
| 13115 | S Colorado Blvd & Exposition Ave |
| 13116 | S Colorado Blvd & Florida Ave |
| 13117 | S Colorado Blvd & Florida Ave |
| 13122 | S Colorado Blvd & Hampden Ave |
| 13124 | S Colorado Blvd & Dickinson Pl |
| 13125 | S Colorado Blvd & Iliff Ave |
| 13126 | S Colorado Blvd & Iliff Ave |
| 13127 | S Colorado Blvd & Iowa Ave |
| 13128 | S Colorado Blvd & Kentucky Ave |
| 13129 | S Colorado Blvd & Kentucky Ave |
| 13130 | S Colorado Blvd & Louisiana Ave |
| 13131 | S Colorado Blvd & Louisiana Ave |
| 13132 | Colorado Blvd & MLK Blvd |
| 13133 | Colorado Blvd & MLK Blvd |
| 13134 | S Colorado Blvd & Mexico Ave |
| 13135 | S Colorado Blvd & Mississippi Ave |
| 13136 | S Colorado Blvd & Mississippi Ave |
| 13137 | Colorado Blvd & Montview Blvd |
| 13138 | Colorado Blvd & Montview Blvd |
| 13140 | S Colorado Blvd & Ohio Ave |
| 13141 | S Colorado Blvd & Ohio Ave |
| 13144 | S Colorado Blvd & Yale Ave |
| 13145 | S Colorado Blvd & Yale Ave |
| 13147 | 47th Ave & Columbine St |
| 13148 | Columbine St & 47th Ave |
| 13154 | Conifer Rd & W 79th Pl |
| 13155 | Conifer Rd & W 79th Pl |
| 13156 | Conifer Rd & W 81st Pl |
| 13157 | Conifer Rd & W 83rd Ave |
| 13158 | Conifer Rd & W 84th Ave |
| 13159 | Conifer Rd & Dakin St |
| 13160 | Conifer Rd & Dakin St |
| 13161 | Conifer Rd & Durango St |
| 13162 | Conifer Rd & Leona Dr |
| 13163 | Conifer Rd & Leona Dr |
| 13165 | Conifer Rd & W Marigold Dr |
| 13179 | Corona St & 11th Ave |
| 13180 | Corona St & 12th Ave |
| 13183 | Corona St & 4th Ave |
| 13184 | Corona St & 6th Ave |
| 13185 | Corona St & 8th Ave |
| 13186 | Corona St & 9th Ave |
| 13187 | Corona St & Colfax Ave |
| 13191 | S Collyer St & Countryside Estates |
| 13192 | Crescent Dr & Baseline Rd |
| 13193 | Crescent Dr & Laurel Ave |
| 13194 | Crescent Dr & Laurel Ave |
| 13212 | Dahlia St & Bruce Randolph Ave |
| 13213 | Dahlia St & 35th Ave |
| 13215 | Dahlia St & 48th Ave |
| 13216 | Dahlia St & 50th Ave |
| 13217 | Dahlia St & 50th Ave |
| 13218 | Dahlia St & 52nd Ave |
| 13219 | Dahlia St & 52nd Ave |
| 13220 | 5400 Block Dahlia St |
| 13221 | 5400 Block Dahlia St |
| 13222 | Dahlia St & 58th Pl |
| 13223 | Dahlia St & 58th Pl |
| 13224 | Dahlia St & 60th Ave |
| 13246 | Dartmouth Ave & Bethany Dr |
| 13247 | W Dartmouth Ave & S Bryant St |
| 13248 | W Dartmouth Ave & S Bryant St |
| 13257 | W Dartmouth Ave & S Dale Ct |
| 13258 | W Dartmouth Ave & S Dale Ct |
| 13264 | W Dartmouth Ave & S Federal Blvd |
| 13265 | W Dartmouth Ave & S Golden Way |
| 13270 | W Dartmouth Ave & S Golden Way |
| 13271 | W Dartmouth Ave & S Hurley Cir |
| 13272 | W Dartmouth Ave & S Hurley Cir |
| 13274 | W Dartmouth Ave & S Ingalls Way |
| 13275 | W Dartmouth Ave & S Ingalls Way |
| 13276 | Dartmouth Ave & Bethany Dr |
| 13279 | Dartmouth Ave & S Kenton St |
| 13280 | Dartmouth Ave & S Kenton St |
| 13281 | W Dartmouth Ave & S Lamar St |
| 13282 | W Dartmouth Ave & S Lamar St |
| 13288 | W Dartmouth Ave & S Newland St |
| 13289 | W Dartmouth Ave & S Newland St |
| 13290 | Dartmouth Ave & S Parker Rd |
| 13293 | 1800 Block W Dartmouth Ave |
| 13294 | 1600 Block W Dartmouth Ave |
| 13296 | W Dartmouth Ave & S Platte River Dr |
| 13297 | W Dartmouth Ave & S Platte River Dr |
| 13306 | W Dartmouth Ave & S Raleigh St |
| 13307 | W Dartmouth Ave & S Reed St |
| 13308 | W Dartmouth Ave & S Reed St |
| 13310 | W Dartmouth Ave & S Santa Fe Dr |
| 13311 | W Dartmouth Ave & S Santa Fe Dr |
| 13312 | W Dartmouth Ave & S Sheridan Blvd Farside |
| 13313 | W Dartmouth Ave & S Sheridan Blvd |
| 13318 | W Dartmouth Ave & S Tejon St |
| 13319 | W Dartmouth Ave & S Teller St |
| 13320 | W Dartmouth Ave & S Teller St |
| 13324 | W Dartmouth Ave & S Winona Ct |
| 13325 | W Dartmouth Ave & S Winona Ct |
| 13326 | W Dartmouth Ave & S Wyandot St |
| 13327 | W Dartmouth Ave & S Zuni St |
| 13329 | W Dartmouth Ave & S Zurich Ct |
| 13330 | W Dartmouth Ave & S Yates St |
| 13338 | S Dayton St & Alameda Ave |
| 13339 | S Dayton St & Center Ave |
| 13350 | Decatur St & W 8th Ave |
| 13353 | Del Mar Cir & Parkview Dr |
| 13354 | Del Mar Cir & Quentin St |
| 13355 | Del Mar Cir W & 6th Ave |
| 13360 | S Depew St & W Evans Ave |
| 13361 | W Jewell Ave & S Depew St |
| 13365 | CO 119 & 63rd St |
| 13367 | Downing St & 11th Ave |
| 13368 | Downing St & 12th Ave |
| 13370 | Downing St & 18th Ave |
| 13371 | Downing St & 20th Ave |
| 13372 | Downing St & 22nd Ave |
| 13373 | Downing St & 22nd Ave |
| 13375 | Downing St & 26th Ave |
| 13379 | Downing St & 31st Ave |
| 13380 | Downing St & 31st Ave |
| 13382 | Downing St & Arapahoe St |
| 13384 | Downing St & 4th Ave |
| 13385 | Downing St & 6th Ave |
| 13386 | Downing St & 8th Ave |
| 13387 | Downing St & 9th Ave |
| 13388 | S Downing St & Alameda Ave |
| 13389 | S Downing St & Alameda Ave |
| 13390 | S Downing St & Bates Ave |
| 13391 | S Downing St & Bates Ave |
| 13392 | S Downing St & Bayaud Ave |
| 13393 | S Downing St & Bayaud Ave |
| 13394 | Downing St & Colfax Ave |
| 13395 | S Downing St & Colorado Ave |
| 13396 | S Downing St & Colorado Ave |
| 13397 | S Downing St & Dartmouth Ave |
| 13398 | S Downing St & Dartmouth Ave |
| 13400 | S Downing St & Evans Ave |
| 13401 | S Downing St & Evans Ave |
| 13402 | S Downing St & Exposition Ave |
| 13403 | S Downing St & Exposition Ave |
| 13404 | S Downing St & Floyd Ave |
| 13405 | S Downing St & Floyd Ave |
| 13406 | S Downing St & Hampden Ave |
| 13407 | S Downing St & Harvard Ave |
| 13408 | S Downing St & Harvard Ave |
| 13409 | S Downing St & Iliff Ave |
| 13410 | S Downing St & Iliff Ave |
| 13412 | S Downing St & Iowa Ave |
| 13415 | S Downing St & Kentucky Ave |
| 13416 | S Downing St & Kentucky Ave |
| 13417 | Downing St & 36th St |
| 13418 | S Downing St & Louisiana Ave |
| 13420 | Downing St & MLK Blvd |
| 13421 | Downing St & MLK Blvd |
| 13422 | S Downing St & Mississippi Ave |
| 13423 | S Downing St & Mississippi Ave |
| 13424 | Downing St & Park Ave |
| 13426 | Downing St & Speer Blvd |
| 13428 | S Downing St & Virginia Ave |
| 13429 | S Downing St & Virginia Ave |
| 13431 | Downing St & Walnut St |
| 13432 | S Downing St & Yale Ave |
| 13433 | S Downing St & Yale Ave |
| 13434 | Downing St & Speer Blvd S |
| 13490 | Easter Ave & S Gaylord St |
| 13491 | Easter Ave & S Vine St |
| 13492 | Easter Ave & S Race St |
| 13493 | Easter Ave & S University Blvd |
| 13501 | S Eastmoor Dr & Princeton Ave |
| 13503 | S Eastmoor Dr & Quincy Ave |
| 13504 | Eisenhower Dr & Arapahoe Ave |
| 13505 | Eisenhower Dr & Arapahoe Ave |
| 13507 | Eisenhower Dr & Harrison Dr |
| 13508 | Eisenhower Dr & Kellogg Cir |
| 13509 | Eisenhower Dr & Kellogg Cir |
| 13510 | Eisenhower Dr & McKinley Dr |
| 13511 | Eisenhower Dr & McKinley Dr |
| 13512 | Eisenhower Dr & Merritt Dr |
| 13514 | S Elati St & Englewood Pkwy |
| 13525 | W Ellsworth Ave & S Elati St |
| 13526 | W Ellsworth Ave & S Cherokee St |
| 13527 | W Ellsworth Ave & S Galapago St |
| 13530 | Elm St & 35th Ave |
| 13537 | Lehigh St & Emerson Ave |
| 13540 | Espana St & Batavia Dr |
| 13550 | Eudora St & 56th Ave |
| 13558 | Evans Ave & S Broadway |
| 13559 | W Evans Ave & S Broadway |
| 13564 | W Evans Ave & S Clay St |
| 13565 | W Evans Ave & S Clay St |
| 13566 | Evans Ave & S Clayton St |
| 13567 | Evans Ave & S Clayton St |
| 13568 | Evans Ave & S Birch St |
| 13572 | Evans Ave & S Cook St |
| 13573 | Evans Ave & S Cook St |
| 13574 | Evans Ave & S Dahlia St |
| 13575 | Evans Ave & S Dahlia St |
| 13576 | W Evans Ave & S Depew St |
| 13577 | Evans Ave & S Downing St |
| 13578 | Evans Ave & S Downing St |
| 13581 | W Evans Ave & S Federal Blvd |
| 13582 | W Evans Ave & S Federal Blvd |
| 13583 | Evans Ave & S Franklin St |
| 13585 | Evans Ave & S Grape St |
| 13586 | Evans Ave & S Grape St |
| 13587 | Evans Ave & S High St |
| 13588 | Evans Ave & S High St |
| 13589 | Evans Ave & S Holly St |
| 13590 | Evans Ave & S Holly St |
| 13591 | W Evans Ave & S Irving St |
| 13592 | W Evans Ave & S Irving St |
| 13593 | Evans Ave & S Jasmine St |
| 13594 | Evans Ave & S Jasmine St |
| 13597 | Evans Ave & S Leyden St |
| 13598 | Evans Ave & S Leyden St |
| 13599 | W Evans Ave & S Lipan St |
| 13600 | W Evans Ave & S Lipan St |
| 13601 | Evans Ave & S Logan St |
| 13602 | Evans Ave & S Logan St |
| 13603 | W Evans Ave & S Lowell Blvd |
| 13604 | W Evans Ave & S Lowell Blvd |
| 13605 | Evans Ave & S Milwaukee St |
| 13606 | Evans Ave & S Milwaukee St |
| 13607 | Evans Ave & S Monaco Pkwy |
| 13608 | Evans Ave & S Monaco Pkwy |
| 13613 | Evans Ave & S Oneida St |
| 13614 | Evans Ave & S Oneida St |
| 13615 | W Evans Ave & S Patton Ct |
| 13617 | Evans Ave & S Pearl St |
| 13618 | Evans Ave & S Pearl St |
| 13619 | W Evans Ave & S Pecos St |
| 13620 | W Evans Ave & S Pecos St |
| 13621 | W Evans Ave & S Platte River D |
| 13622 | W Evans Ave & S Huron St |
| 13624 | Evans Ave & S Quebec |
| 13625 | W Evans Ave & S Quitman St |
| 13626 | W Evans Ave & S Quitman St |
| 13627 | Evans Ave & S Race St |
| 13629 | W Evans Ave & S Sheridan Blvd |
| 13630 | W Evans Ave & S Sheridan Blvd |
| 13633 | W Evans Ave & S Tejon St |
| 13634 | W Evans Ave & S Tejon St |
| 13635 | W Evans Ave & S Tennyson St |
| 13636 | W Evans Ave & S Tennyson St |
| 13638 | Evans Ave & S University Blvd |
| 13639 | Evans Ave & S University Blvd |
| 13640 | W Evans Ave & S Vallejo St |
| 13642 | W Evans Ave & S Winona Ct |
| 13643 | W Evans Ave & S Xavier St |
| 13644 | W Evans Ave & S Xavier St |
| 13645 | W Evans Ave & S Zuni St |
| 13646 | W Evans Ave & S Zuni St |
| 13651 | Exposition Ave & S Blackhawk St |
| 13653 | W Exposition Ave & S Bryant St |
| 13654 | W Exposition Ave & S Bryant St |
| 13655 | W Exposition Ave & S Dale Ct |
| 13656 | W Exposition Ave & S Dale Ct |
| 13657 | W Exposition Ave & S Federal Blvd |
| 13658 | W Exposition Ave & S Federal Blvd |
| 13665 | W Exposition Ave & S Irving St |
| 13672 | W Exposition Ave & S Pecos St |
| 13678 | W Exposition Ave & S Shoshone St |
| 13679 | W Exposition Ave & S Shoshone St |
| 13683 | W Exposition Ave & S Vallejo St |
| 13684 | W Exposition Ave & S Vallejo St |
| 13691 | Federal Blvd & W 100th Ave |
| 13692 | Federal Blvd & W 100th Ave |
| 13693 | Federal Blvd & W 104th Ave Nearside |
| 13694 | Federal Blvd & W 104th Ave |
| 13696 | Federal Blvd & W 108th Ave |
| 13698 | Federal Blvd & W 10th Ave |
| 13699 | Federal Blvd & W 10th Ave |
| 13701 | Federal Blvd & W Holden Pl |
| 13702 | Decatur / Federal Station Gate F |
| 13703 | Decatur / Federal Station Gate E |
| 13704 | Federal Blvd & W 17th Ave |
| 13705 | Federal Blvd & W 1st Ave |
| 13706 | Federal Blvd & W 20th Ave |
| 13707 | Federal Blvd & W 20th Ave |
| 13708 | Federal Blvd & W 23rd Ave |
| 13709 | Federal Blvd & W 23rd Ave |
| 13711 | Federal Blvd & W 26th Ave |
| 13712 | Federal Blvd & W 27th Ave |
| 13713 | Federal Blvd & W 29th Ave |
| 13714 | Federal Blvd & W 29th Ave |
| 13715 | Federal Blvd & W 32nd Ave |
| 13716 | Federal Blvd & W 35th Ave |
| 13717 | Federal Blvd & W 35th Ave |
| 13718 | Federal Blvd & W 38th Ave |
| 13719 | Federal Blvd & W 38th Ave |
| 13720 | Federal Blvd & W 3rd Ave |
| 13721 | Federal Blvd & W 41st Ave |
| 13722 | Federal Blvd & W 41st Ave |
| 13723 | Federal Blvd & W 44th Ave |
| 13724 | Federal Blvd & W 44th Ave |
| 13725 | Federal Blvd & W 46th Ave |
| 13726 | Federal Blvd & W 46th Ave |
| 13727 | Federal Blvd & W 47th Ave |
| 13728 | Federal Blvd & W 47th Ave |
| 13729 | Federal Blvd & W 4th Ave |
| 13730 | Federal Blvd & W 50th Ave |
| 13731 | Federal Blvd & W 50th Ave |
| 13732 | Federal Blvd & W 52nd Ave |
| 13733 | Federal Blvd & W 52nd Ave |
| 13734 | Federal Blvd & W 54th Ave |
| 13735 | Federal Blvd & W 54th Ave |
| 13736 | Federal Blvd & W 56th Ave |
| 13737 | Federal Blvd & W 56th Ave |
| 13738 | Federal Blvd & W 58th Ave |
| 13739 | Federal Blvd & W 58th Ave |
| 13740 | Federal Blvd & W 5th Ave |
| 13741 | Federal Blvd & W 5th Ave |
| 13742 | Federal Blvd & W 60th Ave |
| 13743 | Federal Blvd & W 62nd Ave |
| 13744 | Federal Blvd & W 62nd Ave |
| 13745 | Federal Blvd & W 64th Ave |
| 13746 | Federal Blvd & W 64th Ave |
| 13747 | Federal Blvd & W 65th Pl |
| 13748 | Federal Blvd & W 67th Ave |
| 13749 | Federal Blvd & W 67th Ave |
| 13750 | Federal Blvd & W 6th Ave |
| 13751 | Federal Blvd & W 70th Ave |
| 13752 | Federal Blvd & W 70th Ave |
| 13753 | Federal Blvd & W 72nd Ave |
| 13754 | Federal Blvd & W 72nd Ave |
| 13756 | Federal Blvd & W 74th Ave |
| 13757 | Federal Blvd & W 74th Ave |
| 13758 | Federal Blvd & W 7th Ave |
| 13759 | Federal Blvd & W 80th Ave |
| 13760 | Federal Blvd & W 80th Ave |
| 13761 | Federal Blvd & W 82nd Ave |
| 13762 | Federal Blvd & W 82nd Ave |
| 13763 | Federal Blvd & W 84th Ave |
| 13764 | Federal Blvd & W 84th Ave |
| 13765 | Federal Blvd & W 88th Ave |
| 13766 | Federal Blvd & W 88th Ave |
| 13767 | Federal Blvd & W 8th Ave |
| 13768 | Federal Blvd & W 8th Ave |
| 13769 | Federal Blvd & W 90th Pl |
| 13770 | Federal Blvd & W 90th Pl |
| 13771 | Federal Blvd & W 92nd Ave |
| 13772 | Federal Blvd & W 92nd Ave |
| 13773 | Federal Blvd & W 94th Ave |
| 13774 | Federal Blvd & W 94th Ave |
| 13775 | Federal Blvd & W 95th Ave |
| 13776 | Federal Blvd & W 95th Ave |
| 13777 | Federal Blvd & W 97th Ave |
| 13778 | Federal Blvd & W 97th Ave |
| 13779 | Federal Blvd & W 98th Ave |
| 13780 | Federal Blvd & W 98th Ave |
| 13781 | S Federal Blvd & W Alameda Ave |
| 13782 | S Federal Blvd & W Alameda Ave |
| 13783 | S Federal Blvd & W Amherst Ave |
| 13784 | S Federal Blvd & W Amherst Ave |
| 13786 | S Federal Blvd & W Bates Ave |
| 13787 | S Federal Blvd & W Bayaud Ave |
| 13788 | S Federal Blvd & W Bayaud Ave |
| 13789 | S Federal Blvd & W Belleview Ave |
| 13790 | S Federal Blvd & W Belleview Ave |
| 13791 | S Federal Blvd & W Bellewood Dr |
| 13792 | S Federal Blvd & W Berry Ave |
| 13793 | S Federal Blvd & W Berry Ave |
| 13794 | S Federal Blvd & W Bowles Ave |
| 13797 | S Federal Blvd & S Federal Cir |
| 13798 | S Federal Blvd & S Federal Cir |
| 13799 | S Federal Blvd & W Chenango Ave |
| 13800 | S Federal Blvd & W Colorado Ave |
| 13801 | S Federal Blvd & W Colorado Ave |
| 13802 | S Federal Blvd & W Bates Ave |
| 13803 | Federal Blvd & Cottonwood Dr |
| 13804 | Federal Blvd & Cottonwood Dr |
| 13805 | S Federal Blvd & W Dartmouth Ave |
| 13806 | S Federal Blvd & W Cornell Ave |
| 13807 | S Federal Blvd & W Ellsworth Ave |
| 13809 | S Federal Blvd & W Evans Ave Gate G |
| 13811 | S Federal Blvd & W Exposition Ave |
| 13812 | S Federal Blvd & W Exposition Ave |
| 13813 | S Federal Blvd & W Florida Ave |
| 13814 | S Federal Blvd & W Florida Ave |
| 13815 | S Federal Blvd & W Floyd Ave |
| 13816 | S Federal Blvd & W Floyd Ave |
| 13817 | S Federal Blvd & W Hampden Ave |
| 13818 | S Federal Blvd & W Hampden Ave |
| 13819 | S Federal Blvd & W Harvard Ave |
| 13820 | S Federal Blvd & W Harvard Ave |
| 13821 | Federal Blvd & W Highland Park Pl |
| 13822 | S Federal Blvd & W Iliff Ave |
| 13823 | S Federal Blvd & W Iliff Ave |
| 13824 | Federal Blvd & W 1st Ave |
| 13825 | S Federal Blvd & W Jefferson Ave |
| 13826 | S Federal Blvd & W Jefferson Ave |
| 13827 | S Federal Blvd & W Jewell Ave |
| 13828 | S Federal Blvd & W Jewell Ave |
| 13829 | S Federal Blvd & W Kentucky Ave |
| 13830 | S Federal Blvd & W Kentucky Ave |
| 13831 | Federal Blvd & W Longfellow Pl |
| 13832 | S Federal Blvd & W Louisiana Ave |
| 13833 | S Federal Blvd & W Louisiana Ave |
| 13834 | S Federal Blvd & W Mansfield Ave |
| 13835 | S Federal Blvd & W Mansfield Ave |
| 13836 | S Federal Blvd & W Mississippi Ave |
| 13837 | S Federal Blvd & W Mississippi Ave |
| 13839 | S Federal Blvd & W Oxford Ave |
| 13840 | S Federal Blvd & W Oxford Ave |
| 13841 | S Federal Blvd & W Princeton Pl |
| 13842 | S Federal Blvd & W Princeton Pl |
| 13843 | S Federal Blvd & W Radcliff Ave |
| 13844 | S Federal Blvd & W Radcliff Ave |
| 13846 | S Federal Blvd & W Saratoga Ave |
| 13847 | S Federal Blvd & W Stanford Dr |
| 13848 | S Federal Blvd & W Stanford Dr |
| 13849 | S Federal Blvd & W Progress Ave |
| 13851 | S Federal Blvd & W Union Ave |
| 13852 | S Federal Blvd & W Union Ave |
| 13853 | S Federal Blvd & W Virginia Ave |
| 13854 | S Federal Blvd & W Virginia Ave |
| 13855 | S Federal Blvd & W Yale Ave |
| 13856 | S Federal Blvd & W Yale Ave |
| 13867 | W Florida Ave & S Benton St |
| 13868 | W Florida Ave & S Benton St |
| 13877 | W Florida Ave & S Depew St |
| 13878 | W Florida Ave & S Depew St |
| 13880 | W Florida Ave & S Eaton Ct |
| 13884 | W Florida Ave & S Federal Blvd |
| 13885 | W Florida Ave & S Fenton St |
| 13889 | W Florida Ave & S Harlan St |
| 13890 | W Florida Ave & S Harlan St |
| 13895 | W Florida Ave & S Irving St |
| 13896 | W Florida Ave & S Irving St |
| 13901 | W Florida Ave & Kendall St. |
| 13905 | W Florida Ave & S Kendall St |
| 13911 | W Florida Ave & S Lowell Blvd |
| 13912 | W Florida Ave & S Lowell Blvd |
| 13914 | W Florida Ave & S Marshall St |
| 13915 | W Florida Ave & S Marshall St |
| 13923 | W Florida Ave & S Osceola St |
| 13924 | W Florida Ave & S Osceola St |
| 13929 | W Florida Ave & S Pierce St |
| 13930 | W Florida Ave & S Pierce St |
| 13935 | W Florida Ave & S Quitman St |
| 13936 | W Florida Ave & S Quitman St |
| 13938 | Ken Pratt Blvd & S Bowen St |
| 13939 | S Pratt Pkwy & Ken Pratt Blvd |
| 13940 | W Florida Ave & S Saulsbury St |
| 13941 | W Florida Ave & S Sheridan Blvd |
| 13942 | W Florida Ave & S Sheridan Blvd |
| 13944 | W Florida Ave & S Tennyson St |
| 13945 | W Florida Ave & S Tennyson St |
| 13949 | W Florida Ave & S Upham St |
| 13951 | 7300 Block W Florida Ave |
| 13953 | W Florida Ave & S Wadsworth Blvd |
| 13954 | W Florida Ave & S Winona Way |
| 13955 | W Florida Ave & S Wolff St |
| 13956 | W Florida Ave & S Xavier St |
| 13957 | W Florida Ave & S Xavier St |
| 13960 | Thornton Crossroads & 104th Station Gate F |
| 13983 | Ford St & 22nd St |
| 13984 | Ford St & 24th St |
| 13987 | Forest St & 34th Ave |
| 14000 | Francis St & 12th Ave |
| 14003 | Francis St & Mountain View Ave |
| 14019 | Galapago St & W 2nd Ave |
| 14020 | Galapago St & W 2nd Ave |
| 14021 | Galapago St & W 4th Ave |
| 14022 | Galapago St & W 4th Ave |
| 14023 | Galapago St & W 6th Ave |
| 14024 | Galapago St & W 6th Ave |
| 14026 | Garrison St & W 61st Ave |
| 14036 | Garrison St & Brooks Dr |
| 14037 | Garrison St & Brooks Dr |
| 14042 | Garrison St & Cole Dr |
| 14044 | S Garrison St & W Florida Ave |
| 14045 | S Garrison St & W Florida Ave |
| 14046 | S Garrison St & W Iowa Ave |
| 14047 | S Garrison St & W Jewell Ave |
| 14048 | S Garrison St & W Louisiana Ave |
| 14049 | S Garrison St & W Louisiana Ave |
| 14050 | S Garrison St & W Mexico Ave |
| 14051 | S Garrison St & W Mexico Ave |
| 14052 | S Garrison St & W Mississippi Ave |
| 14053 | Garrison St & Oberon Rd |
| 14054 | Garrison St & Ralston Rd |
| 14072 | Gaylord St & Eppinger Blvd |
| 14075 | S Gaylord St & Louisiana Ave |
| 14076 | S Gaylord St & Mississippi Ave |
| 14085 | Gillaspie Dr & Berea Dr |
| 14087 | Gillaspie Dr & Greenbriar Blvd |
| 14089 | Gillaspie Dr & Heidelberg Dr |
| 14090 | Gillaspie Dr & Julliard St |
| 14091 | Gillaspie Dr & Kittrell Ct |
| 14092 | Girard Ave & S Akron St |
| 14100 | Girard Ave & S Chester Ct |
| 14103 | Glenwood Dr & 29th St |
| 14104 | Glenwood Dr & 29th St |
| 14105 | Glenwood Dr & 30th St |
| 14111 | Grant St & 10th Ave |
| 14112 | Grant St & 12th Ave |
| 14114 | Grant St & 8th Ave |
| 14126 | Greenbriar Blvd & Gillaspie Dr |
| 14129 | Greenbriar Blvd & Toedtli Dr |
| 14131 | Hampden Ave & S Akron St |
| 14132 | Hampden Ave & S Akron St |
| 14134 | Hampden Ave & S Clarkson St |
| 14135 | Hampden Ave & S Clermont St |
| 14136 | Hampden Ave & S Clermont St |
| 14137 | Hampden Ave & S Colorado Blvd |
| 14138 | Hampden Ave & S Dahlia St |
| 14139 | Hampden Ave & S Dahlia St |
| 14140 | Hampden Ave & S Dayton St |
| 14141 | Hampden Ave & S Dayton St |
| 14142 | Hampden Ave & S Downing St |
| 14146 | W Hampden Ave & S Federal Blvd |
| 14147 | Hampden Ave & S Florence St |
| 14148 | Hampden Ave & S Florence St |
| 14149 | Hampden Ave & S Forest St |
| 14150 | Hampden Ave & S Forest St |
| 14154 | Hampden Ave & S Holly St |
| 14155 | Hampden Ave & S Holly St |
| 14156 | W Hampden Ave & S Irving St |
| 14157 | W Hampden Ave & S Irving St |
| 14160 | Hampden Ave & S Kalispell St |
| 14161 | Hampden Ave & S Laredo St |
| 14163 | Hampden Ave & S Monaco Pkwy |
| 14164 | Hampden Ave & S Monaco Pkwy |
| 14166 | Hampden Ave & S Oneida Way |
| 14167 | Hampden Ave & S Oneida Way |
| 14168 | Hampden Ave & S. Pearl St |
| 14169 | Hampden Ave & S Pennsylvania St |
| 14170 | Hampden Ave & S Poplar St |
| 14171 | Hampden Ave & S Poplar St |
| 14174 | Hampden Ave & S Tamarac Dr |
| 14175 | Hampden Ave & S Tamarac Dr |
| 14178 | Hampden Ave & S Verbena St |
| 14179 | Hampden Ave & S Verbena St |
| 14180 | Hampden Ave & S Pearl St |
| 14181 | Hampden Ave & S Willow St |
| 14182 | Hampden Ave & S Willow St |
| 14183 | Hampden Ave & S Yosemite St |
| 14184 | Hampden Ave & S Yosemite St |
| 14202 | Harlan St & W 44th Ave |
| 14203 | Harlan St & W 46th Ave |
| 14204 | Harlan St & W 46th Ave |
| 14205 | Harlan St & W 47th Ave |
| 14206 | Harlan St & W 91st Ave |
| 14207 | Harlan St & W Lakeside Ln |
| 14224 | Havana St & 11th Ave |
| 14225 | Havana St & 11th Ave |
| 14228 | Havana St & 13th Ave |
| 14229 | Havana St & 13th Ave |
| 14230 | S Havana St & Idaho Pl |
| 14231 | S Havana St & Idaho Pl |
| 14233 | Havana St & 17th Ave |
| 14234 | Havana St & 17th Ave |
| 14235 | Havana St & 1st Ave |
| 14236 | Havana St & 1st Ave |
| 14245 | Havana St & 4th Way |
| 14246 | Havana St & 4th Way |
| 14247 | S Havana St & Bayaud Ave |
| 14248 | Havana St & 6th Ave |
| 14249 | Havana St & 6th Ave |
| 14250 | Havana St & 8th Ave |
| 14251 | Havana St & 8th Ave |
| 14252 | S Havana St & Alameda Ave |
| 14254 | S Havana St & Bayaud Ave |
| 14256 | Havana St & Colfax Ave |
| 14257 | Havana St & Colfax Ave |
| 14258 | S Havana St & Dartmouth Ave |
| 14259 | S Havana St & Dartmouth Ave |
| 14260 | S Havana St & Evans Ave |
| 14261 | S Havana St & Evans Ave |
| 14262 | S Havana St & Exposition Ave |
| 14263 | S Havana St & Exposition Ave |
| 14265 | S Havana St & Florida Ave |
| 14266 | S Havana St & Florida Ave |
| 14267 | S Havana St & Girard Ave |
| 14268 | S Havana St & Girard Ave |
| 14269 | S Havana St & Iliff Ave |
| 14270 | S Havana St & Iliff Ave |
| 14271 | S Havana St & Jewell Ave |
| 14272 | S Havana St & Jewell Ave |
| 14274 | S Havana St & Kentucky Ave |
| 14275 | S Havana St & Kentucky Ave |
| 14276 | S Havana St & Mexico Ave |
| 14277 | S Havana St & Mexico Ave |
| 14278 | S Havana St & Mississippi Ave |
| 14279 | S Havana St & Mississippi Ave |
| 14280 | Havana St & Montview Blvd |
| 14282 | S Havana St & S Parker Rd |
| 14283 | S Havana St & Virginia Ave |
| 14284 | S Havana St & Virginia Ave |
| 14285 | S Havana St & Yale Ave |
| 14286 | S Havana St & Yale Ave |
| 14311 | Himalaya St & Batavia Dr |
| 14315 | Hoffman Blvd & Del Mar Cir |
| 14316 | Hoffman Blvd & Potomac St |
| 14317 | Hoffman Blvd & Salem St |
| 14318 | Hoffman Blvd & Tucson St |
| 14319 | Hoffman Blvd & Wheeling St |
| 14320 | Hoffman Blvd & Yost St |
| 14324 | 35th Ave & Holly St |
| 14326 | Holly St & 38th Ave |
| 14332 | Holly St & 62nd Ave |
| 14333 | Holly St & 62nd Ave |
| 14334 | Holly St & 64th Ave |
| 14335 | Holly St & 64th Ave |
| 14336 | Holly St & 66th Way |
| 14337 | Holly St & 66th Way |
| 14339 | Holly St & 67th Ave |
| 14364 | Holly St & CO 2 |
| 14365 | Holly St & CO 2 |
| 14389 | S Holly St & Vale Dr |
| 14406 | Huron St & W 100th Pl |
| 14407 | Huron St & W 100th Pl |
| 14408 | Huron St & W 102nd Pl |
| 14409 | Huron St & W 102nd Pl |
| 14410 | Huron St & W 104th Ave |
| 14412 | 11000 Block Huron St |
| 14413 | 11000 Block Huron St |
| 14414 | Huron St & Community Center Dr |
| 14415 | Huron St & W 112th Ave |
| 14416 | Huron St & W 114th Ave |
| 14417 | Huron St & W 114th Ave |
| 14421 | Huron St & W 104th Ave |
| 14422 | Huron St & W 84th Ave |
| 14423 | Huron St & W 88th Ave |
| 14425 | Huron St & Thornton Pkwy |
| 14426 | Huron St & W 92nd Ave |
| 14427 | Huron St & W 96th Pl |
| 14428 | Huron St & W 96th Pl |
| 14429 | Huron St & W 99th Ave |
| 14430 | Huron St & W 99th Ave |
| 14431 | Huron St & Croke Dr |
| 14432 | Huron St & Croke Dr |
| 14433 | Huron St & Gale Blvd |
| 14434 | Huron St & Fox Dr |
| 14435 | Huron St & Kennedy Dr |
| 14436 | Huron St & Milky Way |
| 14437 | Huron St & Milky Way |
| 14439 | Huron St & Naiad Dr |
| 14442 | Ken Pratt Blvd & S Sunset St |
| 14443 | Wadsworth Pkwy & Church Ranch Blvd |
| 14444 | Wadsworth Pkwy & W 100th Ave |
| 14445 | Wadsworth Pkwy & W 104th Ave |
| 14446 | Wadsworth Pkwy & W 104th Ave |
| 14447 | Wadsworth Pkwy & W 108th Ave |
| 14448 | Wadsworth Pkwy & W 108th Ave |
| 14450 | Wadsworth Pkwy & W 92nd Ave |
| 14451 | Wadsworth Pkwy & W 92nd Ave |
| 14452 | Wadsworth Pkwy & W 94th Ave |
| 14453 | Wadsworth Pkwy & W 94th Ave |
| 14455 | Wadsworth Pkwy & Uptown Ave |
| 14465 | 2000 Block Hwy 224 |
| 14466 | Hwy 224 & Clayton St |
| 14467 | Hwy 224 & Clayton St |
| 14468 | Hwy 224 & Lafayette St |
| 14469 | Hwy 224 & Lafayette St |
| 14470 | 70th Ave & Washington St |
| 14471 | 70th Ave & Washington St |
| 14472 | Hwy 224 & York St |
| 14473 | Hwy 224 & York St |
| 14507 | CO 93 & Mile Post 9 |
| 14508 | CO 93 & Mile Post 9 |
| 14518 | Iliff Ave & S Blackhawk St |
| 14519 | Iliff Ave & S Blackhawk St |
| 14526 | Iliff Ave & S Dayton Way |
| 14530 | Iliff Ave & S Havana St |
| 14531 | Iliff Ave & S Havana St |
| 14532 | Iliff Ave & S Jamaica St |
| 14533 | Iliff Ave & S Jamaica St |
| 14535 | Iliff Ave & S Lima St |
| 14536 | Iliff Ave & S Lima St |
| 14539 | Iliff Ave & S Oswego St |
| 14540 | Iliff Ave & S Oswego St |
| 14541 | Iliff Ave & S Parker Rd |
| 14542 | Iliff Ave & S Parker Rd |
| 14543 | Iliff Ave & S Peoria St |
| 14544 | Iliff Ave & S Peoria St |
| 14545 | Iliff Ave & S Sable Blvd |
| 14546 | Iliff Ave & S Syracuse Way |
| 14549 | Iliff Ave & S Vaughn Way |
| 14552 | Iliff Ave & S Vaughn Way |
| 14553 | Iliff Ave & S Wabash St |
| 14554 | Iliff Ave & S Wabash St |
| 14556 | Iliff Ave & S Xanadu Way |
| 14557 | Iliff Ave & S Xanadu Way |
| 14558 | Iliff Ave & S Yosemite St |
| 14559 | Iliff Ave & S Yosemite St |
| 14568 | Independence St & W 58th Ave |
| 14582 | Iowa Ave & S Downing St |
| 14592 | Iowa Ave & S Pearl St |
| 14593 | Iowa Ave & S Washington St |
| 14595 | Iris Ave & 13th St |
| 14596 | Iris Ave & Broadway |
| 14597 | Iris Ave & 16th St |
| 14598 | Iris Ave & Iris Ct |
| 14599 | Iris Ave & 19th St |
| 14600 | Iris Ave & 19th St |
| 14601 | Iris Ave & 22nd St |
| 14602 | Iris Ave & 28th St |
| 14611 | Iris Ave & Folsom Ave |
| 14612 | Iris Ave & Folsom Ave |
| 14613 | Iris Ave & Hermosa Dr |
| 14615 | Irving St & W 72nd Ave |
| 14619 | S Irving St & W Kentucky Ave |
| 14620 | S Irving St & W Oxford Ave |
| 14621 | S Irving St & W Oxford Ave |
| 14622 | S Irving St & W Walsh Pl |
| 14623 | Ivy St & 50th Ave |
| 14624 | Ivy St & 50th Ave |
| 14626 | Jackson St & 19th St |
| 14629 | Jackson St & 22nd St |
| 14630 | Jackson St & 24th St |
| 14632 | Jackson St & 40th Ave |
| 14634 | Jay Rd & 28th St |
| 14635 | Jay Rd & 55th St |
| 14636 | Jay Rd & 55th St |
| 14637 | Jay Rd & 57th St |
| 14641 | Jay Rd & 63rd St |
| 14648 | Jay Rd & CO 119 |
| 14649 | Jay Rd & CO 119 |
| 14650 | Jay Rd & Juhls Dr |
| 14656 | W Jewell Ave & S Allison St |
| 14657 | W Jewell Ave & S Ammons St |
| 14658 | W Jewell Ave & S Ammons St |
| 14661 | W Jewell Ave & S Cody St |
| 14662 | W Jewell Ave & S Cody Way |
| 14664 | W Jewell Ave & S Estes St |
| 14665 | W Jewell Ave & S Estes St |
| 14667 | W Jewell Ave & S Garrison St |
| 14668 | W Jewell Ave & S Garrison St |
| 14671 | W Jewell Ave & S Independence Ct |
| 14674 | W Jewell Ave & S Independence Ct |
| 14675 | W Jewell Ave & S Ingalls St |
| 14676 | W Jewell Ave & S Ingalls St |
| 14678 | W Jewell Ave & S Kipling St |
| 14679 | W Jewell Ave & S Kipling St |
| 14680 | W Jewell Ave & S Oak St |
| 14681 | W Jewell Ave & S Oak St |
| 14686 | W Jewell Ave & S Pierce St |
| 14687 | W Jewell Ave & S Pierce St |
| 14691 | W Jewell Ave & S Upham St |
| 14693 | W Jewell Ave & S Wadsworth Blvd |
| 14694 | W Jewell Ave & S Wadsworth Blvd |
| 14708 | Josephine St & 9th Ave |
| 14709 | Josephine St & 12th Ave |
| 14710 | Josephine St & 13th Ave |
| 14711 | Josephine St & 17th Ave |
| 14712 | Josephine St & 40th Ave |
| 14713 | Josephine St & 43rd Ave |
| 14714 | Josephine St & 45th Ave |
| 14716 | Josephine St & 8th Ave |
| 14717 | Josephine St & Colfax Ave |
| 14718 | Kalamath St & W 10th Ave |
| 14719 | Kalamath St & W 12th Ave |
| 14720 | Kalamath St & W 13th Ave |
| 14721 | Kalamath St & W 14th Ave |
| 14722 | Kalamath St & W 9th Ave |
| 14723 | Kalamath St & W Colfax Ave |
| 14724 | Stout St & W Colfax Ave |
| 14751 | W Kentucky Ave & S Irving St |
| 14754 | W Kentucky Ave & S Lowell Blvd |
| 14755 | W Kentucky Ave & S Lowell Blvd |
| 14759 | W Kentucky Ave & S Osceola St |
| 14760 | W Kentucky Ave & S Osceola St |
| 14763 | W Kentucky Ave & S Quitman St |
| 14764 | W Kentucky Ave & S Quitman St |
| 14766 | Kentucky Ave & S Rifle St |
| 14767 | Kentucky Ave & S Rifle Way |
| 14768 | Kentucky Ave & S Salida St |
| 14769 | W Kentucky Ave & S Sheridan Blvd |
| 14772 | W Kentucky Ave & S Vrain St |
| 14773 | W Kentucky Ave & S Vrain St |
| 14783 | Kimbark St & 6th Ave  {1103} |
| 14790 | Kipling St & W 10th Ave |
| 14791 | Kipling St & W 10th Ave |
| 14792 | Kipling St & W 11th Ave |
| 14793 | Kipling St & W 11th Ave |
| 14794 | Kipling St & W 13th Pl |
| 14795 | Kipling St & W 13th Pl |
| 14798 | Kipling St & W 17th Ave |
| 14799 | Kipling St & W 17th Pl |
| 14800 | Kipling St & W 20th Ave |
| 14801 | Kipling St & W 20th Ave |
| 14802 | Kipling St & W 23rd Ave |
| 14803 | Kipling St & W 23rd Ave |
| 14804 | Kipling St & W 26th Ave |
| 14805 | Kipling St & W 26th Ave |
| 14806 | Kipling St & W 29th Ave |
| 14807 | Kipling St & W 30th Ave |
| 14810 | Kipling St & W 32nd Ave |
| 14811 | Kipling St & W 32nd Ave |
| 14814 | Kipling St & W 34th Ave |
| 14815 | Kipling St & W 34th Dr |
| 14816 | Kipling St & W 38th Ave |
| 14817 | Kipling St & W 38th Ave |
| 14818 | Kipling St & W 41st Ave |
| 14819 | Kipling St & W 41st Ave |
| 14820 | Kipling St & W 44th Ave |
| 14821 | Kipling St & W 44th Ave |
| 14822 | Kipling St & W 48th Ave |
| 14824 | Kipling St & W 48th Ave |
| 14825 | Kipling St & W 49th Ave |
| 14828 | Kipling St & W 51st Pl |
| 14832 | Kipling St & W 6th Ave North Frontage Rd |
| 14833 | Kipling St & W 70th Ave |
| 14834 | Kipling St & W 70th Ave |
| 14835 | Kipling St & W 72nd Ave |
| 14836 | Kipling St & W 72nd Ave |
| 14837 | Kipling St & W 73rd Pl |
| 14838 | Kipling St & W 73rd Pl |
| 14839 | Kipling St & W 75th Way |
| 14840 | Kipling St & W 75th Way |
| 14841 | Kipling St & W 77th Dr |
| 14842 | Kipling St & W 77th Dr |
| 14843 | Kipling St & W 78th Ave |
| 14844 | Kipling St & W 78th Ave |
| 14845 | Kipling St & W 80th Ave |
| 14846 | Kipling St & W 8th Pl |
| 14847 | Kipling St & W 8th Ave |
| 14851 | S Kipling St & W Alamo Pl |
| 14852 | S Kipling St & W Alamo Pl |
| 14853 | S Kipling St & W Belleview Ave |
| 14854 | S Kipling St & W Belleview Ave |
| 14855 | S Kipling St & W Bowles Ave |
| 14856 | S Kipling St & W Bowles Ave |
| 14859 | Kipling St & W Colfax Ave |
| 14860 | Kipling St & W Colfax Ave |
| 14861 | S Kipling St & W Cornell Pl |
| 14862 | S Kipling St & W Cornell Pl |
| 14863 | S Kipling St & W Evans Ave |
| 14864 | S Kipling St & W Asbury Dr |
| 14865 | S Kipling St & W Fair Dr |
| 14877 | S Kipling St & W Jewell Ave |
| 14878 | S Kipling St & W Hampden Ave |
| 14881 | S Kipling St & W Lehigh Ave |
| 14882 | S Kipling St & W Lehigh Ave |
| 14885 | S Kipling St & W Montgomery Ave |
| 14886 | S Kipling St & Morrison Rd |
| 14887 | S Kipling St & Morrison Rd |
| 14888 | S Kipling St & W Quincy Ave |
| 14889 | S Kipling St & W Quincy Ave |
| 14890 | S Kipling St & W Saratoga Ave |
| 14891 | S Kipling St & W Saratoga Ave |
| 14892 | S Kipling St & S Lakehurst Way |
| 14893 | S Kipling St & W Stanford Ave |
| 14895 | S Kipling St & W Walker Ave |
| 14896 | S Kipling St & W Warren Dr |
| 14897 | S Kipling St & W Warren Dr |
| 14898 | S Kipling St & W Wesley Ave |
| 14899 | S Kipling St & W Wesley Ave |
| 14904 | Knox Ct & W 10th Ave |
| 14905 | Knox Ct & W 10th Ave |
| 14907 | Knox Ct & W 6th Ave |
| 14908 | Knox Ct & W 6th Ave |
| 14909 | Knox Ct & W 8th Ave |
| 14910 | Knox Ct & W 8th Ave |
| 14916 | Lamar St & W 11th Ave |
| 14917 | Lamar St & W 11th Ave |
| 14920 | Lamar St & W 64th Ave |
| 14921 | Lamar St & W 66th Ave |
| 14922 | Lamar St & W 66th Ave |
| 14923 | Lamar St & W 68th Ave |
| 14924 | Lamar St & W 68th Ave |
| 14925 | Lamar St & W 70th Ave |
| 14926 | Lamar St & W 70th Ave |
| 14927 | Lamar St & W 72nd Ave |
| 14928 | Lamar St & W 72nd Ave |
| 14942 | Larimer St & 25th St |
| 14943 | Larimer St & 28th St |
| 14944 | Larimer St & 30th St |
| 14945 | Larimer St & 32nd St |
| 14946 | Larimer St & 34th St |
| 14947 | Larimer St & Downing St |
| 14948 | Laurel Ave & McIntire St |
| 14961 | Lehigh St & Darley Ave |
| 14965 | Lincoln St & 13th Ave |
| 14967 | Lincoln St & 1st Ave |
| 14968 | Lincoln St & 47th Ave |
| 14970 | Lincoln St & 48th Ave |
| 14971 | Lincoln St & 48th Ave |
| 14972 | Lincoln St & 50th Ave |
| 14973 | 50th Ave & Lincoln St |
| 14974 | Lincoln St & 54th Ave |
| 14975 | Lincoln St & 54th Ave |
| 14976 | Lincoln St & 56th Ave |
| 14977 | 56th Ave & Lincoln St |
| 14982 | S Lincoln St & Alameda Ave |
| 14986 | S Lincoln St & Exposition Ave |
| 14988 | S Lincoln St & Virginia Ave |
| 14990 | Lipan St & W 38th Ave |
| 14991 | Lipan St & W 38th Ave |
| 14992 | Lipan St & W 40th Ave |
| 14993 | Lipan St & W 40th Ave |
| 14994 | Lipan St & W 42nd Ave |
| 14995 | Lipan St & W 42nd Ave |
| 14996 | Lipan St & W 44th Ave |
| 14997 | Lipan St & W 44th Ave |
| 14998 | Lipan St & W 45th Ave |
| 14999 | Lipan St & W 45th Ave |
| 15000 | Lipan St & W 46th Ave |
| 15001 | W Littleton Blvd & S Windermere St |
| 15002 | W Littleton Blvd & S Cherokee St |
| 15003 | W Littleton Blvd & S Broadway |
| 15004 | W Littleton Blvd & S Cherokee St |
| 15005 | W Littleton Blvd & S Datura St |
| 15006 | W Littleton Blvd & S Datura St |
| 15008 | W Littleton Blvd & S Fox St |
| 15009 | W Littleton Blvd & S Fox St |
| 15010 | W Littleton Blvd & S Hickory St |
| 15011 | W Littleton Blvd & S Hickory St |
| 15013 | Thornton Crossroads & 104th Station Gate E |
| 15016 | W Littleton Blvd & S Spotswood St |
| 15018 | W Littleton Blvd & S Spotswood St |
| 15019 | W Littleton Blvd & S Windermere St |
| 15024 | Logan Ct & 58th Ave |
| 15025 | Logan Ct & 58th Ave |
| 15032 | Longs Peak Ave & Bowen St |
| 15036 | Longs Peak Ave & Pratt St |
| 15054 | Louisiana Ave & S Downing St |
| 15055 | Louisiana Ave & S Downing St Nearside |
| 15056 | Louisiana / Pearl Station Gate A |
| 15058 | Louisiana Ave & S Franklin St |
| 15059 | 1600 Block Louisiana Ave |
| 15063 | Louisiana Ave & S Tower Rd |
| 15064 | Louisiana Ave & S Tower Rd |
| 15071 | Louisiana Ave & S Yampa Ct |
| 15072 | Louisiana Ave & S Yampa Way |
| 15082 | S Lowell Blvd & W Aqueduct Ave |
| 15083 | S Lowell Blvd & W Arrowhead Rd |
| 15084 | S Lowell Blvd & W Belleview Ave |
| 15085 | S Lowell Blvd & W Belleview Ave |
| 15086 | S Lowell Blvd & W Berry Ave |
| 15087 | S Lowell Blvd & W Berry Ave |
| 15088 | S Lowell Blvd & W Bowles Ave |
| 15089 | 5600 Block S Lowell Blvd |
| 15090 | 5700 Block S Lowell Blvd |
| 15092 | S Lowell Blvd & W Grand Ave |
| 15093 | S Lowell Blvd & W Grand Ave |
| 15094 | S Lowell Blvd & W Kenyon Ave |
| 15095 | S Lowell Blvd & W Kenyon Ave |
| 15096 | 3500 Block S Lowell Blvd |
| 15097 | 3500 Block S Lowell Blvd |
| 15098 | S Lowell Blvd & W Layton Ave |
| 15099 | S Lowell Blvd & W Layton Ave |
| 15102 | S Lowell Blvd & W Mansfield Ave |
| 15103 | S Lowell Blvd & W Mansfield Ave |
| 15104 | S Lowell Blvd & W Oxford Ave |
| 15105 | S Lowell Blvd & W Quincy Ave |
| 15106 | S Lowell Blvd & W Quincy Ave |
| 15107 | S Lowell Blvd & W Radcliff Ave |
| 15108 | S Lowell Blvd & W Edgemore Pl |
| 15109 | S Lowell Blvd & W Tufts Ave |
| 15110 | S Lowell Blvd & W Tufts Ave |
| 15111 | S Lowell Blvd & W Wagontrail Dr |
| 15112 | S Lowell Blvd & W Wagontrail Dr |
| 15122 | Lowry Blvd & Rampart Way |
| 15130 | Madison St & 28th Ave |
| 15131 | Madison St & 29th Ave |
| 15141 | Main St & 11th Ave |
| 15142 | Main St & 11th Ave |
| 15143 | Main St & 15th Ave |
| 15144 | Main St & 15th Ave |
| 15145 | Main St & 17th Ave |
| 15146 | Main St & 1st Ave |
| 15151 | Main St & 3rd Ave |
| 15159 | Main St & 9th Ave |
| 15161 | S Main St & St Vrain Greenbelt |
| 15162 | S Main St & St Vrain Greenbelt |
| 15165 | S Main St & Ken Pratt Blvd |
| 15166 | S Main St & Delaware Ave |
| 15167 | S Main St & Grand Ave |
| 15168 | S Main St & Ken Pratt Blvd |
| 15173 | Main St & Mountain View Ave |
| 15174 | Main St & Mountain View Ave |
| 15176 | W Main St & S Rio Grande St |
| 15177 | Manhattan Dr & Baseline Rd |
| 15179 | Manhattan Dr & Cimmaron Way |
| 15180 | Manhattan Dr & Cimmaron Way |
| 15181 | Manhattan Dr & Illini Way |
| 15182 | Manhattan Dr & Illini Way |
| 15183 | Manhattan Dr & Seminole Dr |
| 15185 | Manhattan Dr & Kewanee Dr |
| 15186 | Manhattan Dr & Kewanee Dr |
| 15187 | Manhattan Dr & South Boulder Rd |
| 15188 | Manhattan Dr & South Boulder Rd |
| 15190 | Manhattan Dr & Santa Clara Pl |
| 15192 | Mansfield Ave & S Telluride Ct |
| 15193 | Mansfield Ave & Loyola Pl |
| 15194 | Mansfield Ave & Milan Cir |
| 15195 | Mansfield Ave & Nassau Dr |
| 15196 | Mansfield Ave & Nassau Dr |
| 15197 | S Reservoir Rd & Mansfield Ave |
| 15198 | Mansfield Ave & S Richfield St |
| 15199 | Mansfield Ave & S Richfield St |
| 15200 | Mansfield Ave & S Rifle Way |
| 15201 | Mansfield Ave & S Rifle Way |
| 15203 | Mansfield Ave & S Uravan St |
| 15206 | Mansfield Ave & S Truckee Ct |
| 15212 | Marion St & Walnut St |
| 15222 | MLK Blvd & Albion St |
| 15224 | MLK Blvd & Birch St |
| 15225 | MLK Blvd & Birch St |
| 15226 | MLK Blvd & Colorado Blvd |
| 15227 | MLK Blvd & Dahlia St |
| 15228 | MLK Blvd & Dahlia St |
| 15229 | MLK Blvd & Elizabeth St |
| 15230 | MLK Blvd & Fairfax St |
| 15231 | MLK Blvd & Fillmore St |
| 15232 | MLK Blvd & Fillmore St |
| 15234 | MLK Blvd & Franklin St |
| 15235 | MLK Blvd & Grape St |
| 15239 | MLK Blvd & Krameria St |
| 15240 | MLK Blvd & Krameria St |
| 15241 | MLK Blvd & Madison St |
| 15242 | MLK Blvd & Madison St |
| 15243 | MLK Blvd & Marion St |
| 15244 | MLK Blvd & Magnolia St |
| 15245 | MLK Blvd & Monaco Pkwy |
| 15246 | MLK Blvd & Oneida St |
| 15247 | MLK Blvd & Oneida St |
| 15249 | MLK Blvd & Pontiac St |
| 15252 | MLK Blvd & Steele St |
| 15253 | MLK Blvd & Steele St |
| 15254 | MLK Blvd & Quebec St |
| 15256 | MLK Blvd & Vine St |
| 15257 | MLK Blvd & Gilpin St |
| 15258 | MLK Blvd & York St |
| 15272 | Maxwell Pl & Atchison St |
| 15273 | Maxwell Pl & Atchison St |
| 15274 | Maxwell Pl & Crown Blvd |
| 15275 | Maxwell Pl & Crown Blvd |
| 15276 | Maxwell Pl & Crystal St |
| 15277 | Maxwell Pl & Elkhart St |
| 15278 | Maxwell Pl & Elkhart St |
| 15279 | Maxwell Pl & Pensacola Dr |
| 15280 | Maxwell Pl & Sable St |
| 15281 | Maxwell Pl & Sable St |
| 15282 | Maxwell Pl & Wheeling St |
| 15283 | Maxwell Pl & Wheeling St |
| 15285 | Maxwell Pl & Yost Ct |
| 15286 | Maxwell Pl & Yost Ct |
| 15287 | McIntire St & Pennsylvania Ave |
| 15288 | McIntire St & Shoup Pl |
| 15292 | Thornton Crossroads & 104th Station Gate D |
| 15319 | Mississippi Ave & S Colorado Blvd Farside |
| 15320 | Mississippi Ave & S Cherry St |
| 15321 | Mississippi Ave & S Birch St |
| 15323 | W Mississippi Ave & S Broadway |
| 15324 | W Mississippi Ave & S Bryant St |
| 15325 | W Mississippi Ave & S Bryant St |
| 15328 | Mississippi Ave & S Chambers Rd |
| 15329 | Mississippi Ave & S Chambers Rd |
| 15334 | Mississippi Ave & S Colorado Blvd Nearside |
| 15335 | Mississippi Ave & S Colorado Blvd Nearside |
| 15338 | W Mississippi Ave & S Dale Ct |
| 15339 | W Mississippi Ave & S Dale Ct |
| 15340 | Mississippi Ave & S Dayton St |
| 15341 | Mississippi Ave & S Dayton St |
| 15342 | W Mississippi Ave & S Depew St |
| 15343 | W Mississippi Ave & S Depew St |
| 15346 | Mississippi Ave & S Elizabeth St |
| 15347 | Mississippi Ave & S Elizabeth St |
| 15348 | Mississippi Ave & S Elkhart St |
| 15350 | Mississippi Ave & S Elkhart St |
| 15355 | W Mississippi Ave & S Federal Blvd |
| 15357 | Mississippi Ave & S Fulton St |
| 15358 | Mississippi Ave & S Fulton St |
| 15359 | W Mississippi Ave & S Galapago St |
| 15360 | W Mississippi Ave & S Galapago St |
| 15365 | Mississippi Ave & S Gaylord St |
| 15366 | Mississippi Ave & S Geneva St |
| 15367 | W Mississippi Ave & S Harlan St |
| 15368 | W Mississippi Ave & S Harlan St |
| 15369 | Mississippi Ave & S Havana St |
| 15370 | Mississippi Ave & S Havana St |
| 15374 | Mississippi Ave & S Ironton St |
| 15377 | W Mississippi Ave & S Jason St |
| 15378 | W Mississippi Ave & S Jason St |
| 15381 | Mississippi Ave & S Joliet St |
| 15383 | Mississippi Ave & S Kalispell St |
| 15384 | Mississippi Ave & S Kalispell St |
| 15390 | W Mississippi Ave & S Lamar St |
| 15391 | W Mississippi Ave & S Marshall St |
| 15393 | Mississippi Ave & S Lansing St |
| 15394 | Mississippi Ave & S Lewiston St |
| 15395 | Mississippi Ave & S Lewiston St |
| 15397 | Mississippi Ave & S Leyden St |
| 15398 | Mississippi Ave & S Leyden St |
| 15402 | Mississippi Ave & S Madison St |
| 15403 | Mississippi Ave & S Madison St |
| 15404 | W Mississippi Ave & S Mariposa St |
| 15405 | W Mississippi Ave & S Mariposa St |
| 15408 | Mississippi Ave & S Moline St |
| 15409 | Mississippi Ave & S Moline St |
| 15410 | Mississippi Ave & S Monaco Pkwy |
| 15411 | Mississippi Ave & S Monaco Pkwy |
| 15412 | Mississippi Ave & S Kansas Pl |
| 15413 | Mississippi Ave & S Norfolk St |
| 15416 | Mississippi Ave & S Oneida St |
| 15417 | Mississippi Ave & S Oneida St |
| 15420 | Mississippi Ave & S Kansas Pl |
| 15422 | Mississippi Ave & S Peoria St |
| 15423 | Mississippi Ave & S Peoria St |
| 15424 | W Mississippi Ave & S Pierce St |
| 15425 | W Mississippi Ave & S Pierce St |
| 15426 | S Potomac St & Louisiana Ave |
| 15428 | Mississippi Ave & S Quebec St |
| 15430 | Mississippi Ave & S Quentin St |
| 15433 | W Mississippi Ave & S Quivas St |
| 15434 | W Mississippi Ave & S Quivas St |
| 15435 | W Mississippi Ave & S Raritan St |
| 15436 | W Mississippi Ave & S Raritan St |
| 15437 | W Mississippi Ave & S Reed St |
| 15438 | W Mississippi Ave & S Reed St |
| 15439 | Mississippi Ave & S Alton St |
| 15440 | Mississippi Ave & S Alton St |
| 15441 | Mississippi Ave & S Sable Blvd |
| 15443 | W Mississippi Ave & S Sheridan Blvd |
| 15445 | Mississippi Ave & S Steele St |
| 15446 | Mississippi Ave & S Steele St |
| 15447 | Mississippi Ave & S Tamarac St |
| 15448 | Mississippi Ave & S Tamarac St |
| 15451 | Mississippi Ave & S Troy St |
| 15454 | Mississippi Ave & S University Blvd |
| 15455 | Mississippi Ave & S University Blvd |
| 15456 | W Mississippi Ave & S Teller St |
| 15457 | W Mississippi Ave & S Teller St |
| 15460 | Mississippi Ave & S Valentia St |
| 15461 | Mississippi Ave & S Valentia St |
| 15462 | W Mississippi Ave & S Vallejo St |
| 15467 | W Mississippi Ave & S Wadsworth Blvd |
| 15469 | W Mississippi Ave & S Vallejo St |
| 15481 | 56th Ave & Monaco St |
| 15485 | Monaco St & 64th Ave |
| 15486 | Monaco St & 65th Pl |
| 15487 | Monaco St & 65th Pl |
| 15488 | Monaco St & 67th Ave |
| 15489 | Monaco St & 67th Ave |
| 15490 | Monaco St & 69th Ave |
| 15491 | Monaco St & 69th Ave |
| 15493 | Monaco Pkwy & 10th Ave |
| 15494 | Monaco Pkwy & 10th Ave |
| 15495 | Monaco Pkwy & 12th Ave |
| 15496 | Monaco Pkwy & 12th Ave |
| 15497 | Monaco Pkwy & 14th Ave |
| 15498 | Monaco Pkwy & 17th Ave |
| 15499 | Monaco Pkwy & 17th Ave |
| 15500 | Monaco Pkwy & 1st Ave |
| 15501 | Monaco Pkwy & 1st Ave |
| 15502 | Monaco Pkwy & 23rd Ave |
| 15503 | Monaco Pkwy & 23rd Ave |
| 15504 | Monaco Pkwy & 26th Ave |
| 15505 | Monaco Pkwy & 26th Ave |
| 15506 | Monaco Pkwy & 29th Ave |
| 15507 | Monaco Pkwy & 29th Ave |
| 15508 | Monaco Pkwy & 4th Ave |
| 15509 | Monaco Pkwy & 4th Ave |
| 15510 | Monaco Pkwy & 6th Ave |
| 15511 | Monaco Pkwy & 6th Ave |
| 15512 | Monaco Pkwy & 8th Ave |
| 15513 | Monaco Pkwy & 8th Ave |
| 15514 | S Monaco Pkwy & Alameda Ave |
| 15515 | S Monaco Pkwy & Alameda Ave |
| 15516 | S Monaco Pkwy & Arizona Ave |
| 15517 | S Monaco Pkwy & Arizona Ave |
| 15518 | S Monaco Pkwy & Baker Pl |
| 15519 | S Monaco Pkwy & Bates Ave |
| 15520 | S Monaco Pkwy & Bates Ave |
| 15521 | S Monaco Pkwy & Carter Cir |
| 15522 | S Monaco Pkwy & Carter Cir |
| 15523 | S Monaco Pkwy & Cedar Ave |
| 15524 | S Monaco Pkwy & Cedar Ave |
| 15526 | S Monaco Pkwy & Cherry Crk Dr |
| 15528 | Monaco Pkwy & Colfax Ave |
| 15529 | Monaco Pkwy & Colfax Ave |
| 15530 | S Monaco Pkwy & Eastman Ave |
| 15531 | S Monaco Pkwy & Eastman Ave |
| 15532 | S Monaco Pkwy & Evans Ave |
| 15533 | S Monaco Pkwy & Evans Ave |
| 15534 | S Monaco Pkwy & Exposition Ave |
| 15535 | S Monaco Pkwy & Florida Ave |
| 15536 | S Monaco Pkwy & Florida Ave |
| 15537 | S Monaco Pkwy & Floyd Ave |
| 15538 | S Monaco Pkwy & Floyd Ave |
| 15539 | S Monaco Pkwy & Hampden Ave |
| 15540 | S Monaco Pkwy & Hampden Ave |
| 15541 | S Monaco Pkwy & Harvard Ave |
| 15542 | S Monaco Pkwy & Iliff Ave |
| 15543 | S Monaco Pkwy & Iliff Ave |
| 15544 | S Monaco Pkwy & S Newport Way |
| 15545 | S Monaco Pkwy & Jewell Ave |
| 15546 | S Monaco Pkwy & Jewell Ave |
| 15547 | S Monaco Pkwy & Kentucky Ave |
| 15548 | S Monaco Pkwy & Kentucky Ave |
| 15550 | S Monaco Pkwy & Leetsdale Dr |
| 15551 | S Monaco Pkwy & Mansfield Ave |
| 15552 | S Monaco Pkwy & Mansfield Ave |
| 15554 | Monaco Pkwy & MLK Blvd |
| 15555 | S Monaco Pkwy & Mexico Ave |
| 15556 | S Monaco Pkwy & Mexico Ave |
| 15557 | S Monaco Pkwy & Mississippi Ave |
| 15558 | S Monaco Pkwy & Mississippi Ave |
| 15559 | Monaco Pkwy & Montview Blvd |
| 15560 | Monaco Pkwy & Montview Blvd |
| 15561 | S Monaco St & S Newport Way |
| 15562 | S Monaco Pkwy & S Niagara Way |
| 15563 | S Monaco Pkwy & S Niagara Way |
| 15568 | S Monaco Pkwy & Virginia Ave |
| 15569 | S Monaco Pkwy & Yale Ave |
| 15570 | S Monaco Pkwy & Yale Ave |
| 15572 | Montview Blvd & Beeler St |
| 15574 | Montview Blvd & Beeler St |
| 15575 | Montview Blvd & Clinton St |
| 15576 | Montview Blvd & Clinton St |
| 15577 | Montview Blvd & Dayton St |
| 15578 | Montview Blvd & Dayton St |
| 15579 | Montview Blvd & Florence St |
| 15580 | Montview Blvd & Florence St |
| 15581 | Montview Blvd & Galena St |
| 15582 | Montview Blvd & Galena St |
| 15583 | Montview Blvd & Havana St |
| 15584 | Montview Blvd & Havana St |
| 15585 | Montview Blvd & Jamaica St |
| 15586 | Montview Blvd & Jamaica St |
| 15587 | Montview Blvd & Kingston St |
| 15588 | Montview Blvd & Kingston St |
| 15589 | Montview Blvd & Moline St |
| 15590 | Montview Blvd & Moline St |
| 15591 | Montview Blvd & Nome St |
| 15592 | Montview Blvd & Nome St |
| 15593 | Montview Blvd & Peoria St |
| 15600 | Montview Blvd & Syracuse St |
| 15602 | Montview Blvd & Trenton St |
| 15603 | Montview Blvd & Trenton St |
| 15604 | Montview Blvd & Valentia St |
| 15606 | Montview Blvd & Valentia St |
| 15607 | Montview Blvd & Willow St |
| 15608 | Montview Blvd & Willow St |
| 15609 | Montview Blvd & Yosemite St |
| 15610 | Montview Blvd & Yosemite St |
| 15611 | Moorhead Ave & 27th Way |
| 15612 | Moorhead Ave & 27th Way |
| 15613 | Moorhead Ave & 29th St |
| 15614 | Moorhead Ave & 29th St |
| 15615 | Moorhead Ave & S 36th St |
| 15616 | Moorhead Ave & S 36th St |
| 15617 | Moorhead Ave & Ash Ave |
| 15618 | Moorhead Ave & Ash Ave |
| 15619 | Moorhead Ave & Davidson Pl |
| 15620 | Moorhead Ave & Davidson Pl |
| 15621 | Moorhead Ave & Fuller Ct |
| 15622 | Moorhead Ave & Fuller Ct |
| 15623 | Moorhead Ave & Hamilton Ct |
| 15624 | Moorhead Ave & Hamilton Ct |
| 15625 | Moorhead Ave & Martin Dr |
| 15626 | Moorhead Ave & Martin Dr |
| 15628 | Moorhead Ave & Table Mesa Dr |
| 15629 | Moorhead Ave & Table Mesa Dr |
| 15633 | Mountain View Ave & Francis St |
| 15634 | Mountain View Ave & Frontier Dr |
| 15645 | Mountain View Ave & Linden St |
| 15646 | Mountain View Ave & Linden St |
| 15648 | Mountain View Ave & Stuart St |
| 15649 | Mountain View Ave & Tulip St |
| 15651 | Mountain View Ave & Vivian St |
| 15652 | Mountain View Ave & Vivian St |
| 15692 | Oberon Rd & W 64th Ave |
| 15693 | Oberon Rd & W 64th Ave |
| 15694 | Oberon Rd & W 65th Ave |
| 15695 | Oberon Rd & W 65th Ave |
| 15696 | Oberon Rd & Garrison St |
| 15698 | Ogden St & 17th Ave |
| 15701 | South Golden Rd & W 12th Ave |
| 15702 | South Golden Rd & W 12th Ave |
| 15703 | South Golden Rd & W 16th Ave |
| 15704 | South Golden Rd & Camp George West |
| 15705 | South Golden Rd & Camp George West |
| 15706 | South Golden Rd & Grand Ct |
| 15707 | South Golden Rd & Grand Ct |
| 15711 | South Golden Rd & Johnson Rd |
| 15712 | South Golden Rd & Isabell St |
| 15713 | South Golden Rd & Isabell St |
| 15714 | South Golden Rd & Lunnonhaus Dr |
| 15715 | South Golden Rd & Lunnonhaus Dr |
| 15716 | South Golden Rd & McIntyre St |
| 15717 | South Golden Rd & Moss St |
| 15718 | South Golden Rd & Mt Vernon Rd |
| 15719 | South Golden Rd & Pike St |
| 15720 | South Golden Rd & Pike St |
| 15721 | South Golden Rd & Quaker St |
| 15722 | South Golden Rd & Quaker St |
| 15723 | South Golden Rd & Sunset Dr |
| 15724 | South Golden Rd & Sunset Dr |
| 15725 | South Golden Rd & Ulysses St |
| 15726 | South Golden Rd & Ulysses St |
| 15727 | South Golden Rd & Ulysses St |
| 15729 | South Golden Rd & Utah St |
| 15730 | South Golden Rd & Mt Vernon Rd |
| 15742 | Wadsworth Blvd & W 60th Ave |
| 15743 | Wadsworth Blvd & W 62nd Ave |
| 15744 | Wadsworth Blvd & W 64th Ave |
| 15746 | Wadsworth Blvd & Ralston Rd |
| 15758 | W Oxford Ave & S Knox Ct |
| 15759 | W Oxford Ave & S Knox Ct |
| 15760 | W Oxford Ave & S Lowell Blvd |
| 15764 | Parfet St & W 6th Ave North Frontage Rd |
| 15765 | Parfet St & W 6th Ave North Frontage Rd |
| 15766 | Parfet St & W 8th Ave |
| 15770 | S Parker Rd & Lehigh Ave |
| 15772 | S Parker Rd & Dartmouth Ave |
| 15773 | S Parker Rd & Dartmouth Ave |
| 15774 | S Parker Rd & S Peoria St |
| 15777 | S Parker Rd & S Havana St |
| 15778 | S Parker Rd & Mississippi Ave Farside |
| 15780 | S Parker Rd & S Peoria St |
| 15783 | S Parker Rd & S Quebec St |
| 15787 | S Parker Rd & Yale Ave Farside |
| 15800 | S Pearl St & Florida Ave |
| 15801 | S Pearl St & Florida Ave |
| 15808 | S Pearl St & Louisiana Ave |
| 15815 | W 100th Ave & Pecos St |
| 15819 | Pecos St & W 46th Ave |
| 15820 | Pecos St & W 47th Ave |
| 15821 | Pecos St & W 47th Ave |
| 15822 | Pecos St & W 48th Ave |
| 15823 | Pecos St & W 48th Ave |
| 15824 | Pecos St & W 50th Ave |
| 15825 | Pecos St & W 50th Ave |
| 15826 | Pecos St & W 51st Ave |
| 15827 | Pecos St & W 51st Ave |
| 15828 | Pecos St & W 52nd Ave |
| 15829 | Pecos St & W 52nd Ave |
| 15830 | Pecos St & W 54th Pl |
| 15831 | Pecos St & W 54th Pl |
| 15832 | Pecos St & W 56th Ave |
| 15833 | Pecos St & W 56th Ave |
| 15837 | Pecos St & W 64th Ave N |
| 15839 | Pecos St & W 64th Ave S |
| 15840 | Pecos St & W 68th Ave |
| 15841 | Pecos St & W 68th Ave |
| 15842 | Pecos St & W 70th Ave |
| 15843 | Pecos St & W 70th Pl |
| 15844 | Pecos St & W 72nd Ave |
| 15845 | Pecos St & W 72nd Ave |
| 15848 | Pecos St & El Paso Blvd |
| 15849 | Pecos St & W 76th Ave |
| 15850 | Pecos St & W 79th Way |
| 15851 | Pecos St & W 79th Way |
| 15852 | Pecos St & W 81st Pl |
| 15853 | Pecos St & W 83rd Ave |
| 15854 | Pecos St & W 84th Ave |
| 15855 | Pecos St & W 84th Ave |
| 15856 | Pecos St & W 90th Ave |
| 15857 | Pecos St & W 92nd Ave |
| 15858 | Pecos St & W 92nd Ave |
| 15859 | 9400 Block Pecos St |
| 15860 | Pecos St & Cherrywood St |
| 15861 | Pecos St & W 96th Ave |
| 15862 | Pecos St & W 96th Ave |
| 15863 | Pecos St & W 97th Ave |
| 15864 | Pecos St & W 97th Ave |
| 15868 | Pecos St & Del Norte St |
| 15874 | Pecos St & W 90th Ave |
| 15875 | Pecos St & Elmwood Ln |
| 15876 | Pecos St & Elmwood Ln |
| 15878 | Pecos St & W Marigold Dr |
| 15879 | Pecos St & Milky Way |
| 15880 | Pecos St & Milky Way |
| 15881 | Pecos St & Nola Dr |
| 15885 | Peoria St & 11th Ave |
| 15887 | Peoria St & 13th Ave |
| 15888 | Peoria St & 13th Ave |
| 15891 | Peoria St & 17th Ave |
| 15892 | Peoria St & 17th Ave |
| 15894 | Peoria St & 1st Ave |
| 15896 | Peoria St & 23rd Ave |
| 15897 | Peoria St & 25th Ave |
| 15898 | Peoria St & 25th Ave |
| 15899 | Peoria St & 2nd Ave |
| 15901 | Peoria St & 30th Ave |
| 15905 | Peoria St & 39th Ave |
| 15906 | Peoria St & 39th Ave |
| 15909 | Peoria St & 46th Ave |
| 15910 | Peoria St & 46th Ave |
| 15911 | Peoria St & 47th Ave |
| 15912 | Peoria St & 6th Ave |
| 15913 | S Peoria St & Alameda Ave |
| 15914 | S Peoria St & Alameda Ave |
| 15916 | S Peoria St & Amherst Way |
| 15917 | S Peoria St & Archer Pl |
| 15918 | S Peoria St & Archer Pl |
| 15921 | Peoria St & Colfax Ave |
| 15922 | Peoria St & Colfax Ave |
| 15924 | S Peoria St & Dakota Ave |
| 15925 | S Peoria St & Dartmouth Ave |
| 15926 | Peoria St & Del Mar Cir N |
| 15927 | Peoria St & Del Mar Cir N |
| 15929 | S Peoria St & Exposition Dr |
| 15930 | S Peoria St & Ohio Ave |
| 15931 | S Peoria St & Florida Dr |
| 15932 | S Peoria St & Florida Ave |
| 15933 | S Peoria St & Ford Ave |
| 15934 | S Peoria St & Ford Ave |
| 15935 | S Peoria St & Iliff Ave |
| 15936 | S Peoria St & Iliff Ave |
| 15937 | S Peoria St & Jewell Ave |
| 15938 | S Peoria St & Jewell Ave |
| 15939 | S Peoria St & Louisiana Ave |
| 15940 | S Peoria St & Louisiana Ave |
| 15941 | S Peoria St & Maple Ave |
| 15942 | S Peoria St & Maple Ave |
| 15943 | S Peoria St & Mexico Ave |
| 15944 | S Peoria St & Mexico Ave |
| 15945 | S Peoria St & Mississippi Ave |
| 15946 | S Peoria St & Mississippi Ave |
| 15947 | Peoria St & Montview Blvd |
| 15948 | Peoria St & Montview Blvd |
| 15949 | S Peoria St & S Parker Rd |
| 15950 | S Peoria St & Dakota Ave |
| 15952 | S Peoria St & Virginia Ave |
| 15953 | S Peoria St & Virginia Dr |
| 15954 | S Peoria St & Yale Ave |
| 15955 | S Peoria St & Yale Ave |
| 15968 | Pierce St & W 11th Ave |
| 15970 | Pierce St & W 13th Ave |
| 15971 | Pierce St & W 14th Ave |
| 16056 | Pontiac St & 49th Ave |
| 16059 | Potomac St & Potomac Cir |
| 16060 | Potomac St & 6th Ave |
| 16081 | S Prince St & W Church Ave Gate E |
| 16101 | Princeton Ave & S Oneida St |
| 16102 | Princeton Ave & S Oneida St |
| 16103 | S Eastmoor Dr & Princeton Ave |
| 16112 | Quebec St & 11th Ave |
| 16113 | Quebec St & 11th Ave |
| 16114 | Quebec St & 12th Ave |
| 16115 | Quebec St & 13th Ave |
| 16116 | Quebec St & 13th Ave |
| 16119 | Quebec St & 1st Ave |
| 16120 | Quebec St & 1st Ave |
| 16121 | Quebec St & 23rd Ave |
| 16122 | Quebec St & 23rd Ave |
| 16124 | Quebec St & 26th Ave |
| 16125 | Quebec St & 29th Ave |
| 16126 | Quebec St & 29th Ave |
| 16128 | Quebec St & 35th Ave |
| 16130 | Quebec St & 35th Ave |
| 16133 | Quebec St & 3rd Ave |
| 16134 | Quebec St & 3rd Ave |
| 16138 | Quebec St & 6th Ave |
| 16139 | Quebec St & 6th Ave |
| 16143 | Quebec St & 8th Ave |
| 16144 | Quebec St & 8th Ave |
| 16145 | S Quebec St & Amherst Ave |
| 16146 | S Quebec St & Amherst Ave |
| 16156 | S Quebec St & Cornell Ave |
| 16157 | S Quebec St & Cornell Ave |
| 16160 | S Quebec St & Dartmouth Ave |
| 16161 | S Tamarac Dr & Dartmouth Ave |
| 16173 | S Quebec St & S Quebec Way Farside |
| 16174 | Quebec St & Montview Blvd |
| 16178 | S Quebec St & Leetsdale Dr |
| 16181 | Quebec St & Richthofen Pl |
| 16190 | Quincy Ave & S Chambers Rd |
| 16191 | Quincy Ave & S Tamarac Pkwy |
| 16192 | Quincy Ave & S Tamarac Pkwy |
| 16195 | Quincy Ave & S Atchison Way |
| 16196 | Quincy Ave & S Atchison Way |
| 16199 | Quincy Ave & S Chambers Way |
| 16200 | Quincy Ave & S Chambers Way |
| 16201 | Quincy Ave & S Carson Way |
| 16202 | Quincy Ave & S Quebec St |
| 16204 | W Quincy Ave & S Irving St |
| 16205 | W Quincy Ave & S Irving St |
| 16206 | Quincy Ave & S Memphis St |
| 16207 | Quincy Ave & S Memphis St |
| 16209 | Quincy Ave & S Nucla St |
| 16210 | Quincy Ave & S Nucla St |
| 16214 | Quincy Ave & Pheasant Run Pkwy |
| 16215 | Quincy Ave & S Eagle Ct |
| 16219 | Quincy Ave & Smoky Hill Rd |
| 16220 | Quincy Ave & S Syracuse St |
| 16221 | Quincy Ave & S Syracuse St |
| 16233 | S Race St & Briarwood Ave |
| 16235 | S Race St & Davies Pl |
| 16237 | S Race St & Davies Pl |
| 16242 | S Raleigh St & W Amherst Ave |
| 16243 | S Raleigh St & W Amherst Ave |
| 16244 | S Raleigh St & W Bates Ave |
| 16245 | S Raleigh St & W Bates Ave |
| 16246 | S Raleigh St & W Dartmouth Ave |
| 16254 | S Raleigh St & W Yale Ave |
| 16255 | Independence St & Ralston Rd |
| 16257 | Ralston Rd & W 59th Pl |
| 16258 | Ralston Rd & W 59th Ave |
| 16259 | Ralston Rd & Allendale Dr |
| 16272 | W 58th Ave & Independence St |
| 16273 | Ralston Rd & Miller St |
| 16274 | Ralston Rd & W 63rd Pl |
| 16275 | W 64th Ave & Oak St |
| 16277 | Ralston Rd & Rensselaer Dr |
| 16278 | Ralston Rd & Rensselaer Dr |
| 16297 | S Reservoir Rd & S Ceylon Way |
| 16298 | S Reservoir Rd & S Ceylon Way |
| 16299 | 3900 Block S Reservoir Rd |
| 16300 | 3900 Block S Reservoir Rd |
| 16301 | S Reservoir Rd & Princeton Dr |
| 16302 | S Reservoir Rd & Princeton Dr |
| 16303 | S Reservoir Rd & Quincy Ave |
| 16323 | W Cross Dr & S Estes St |
| 16324 | Southwest Plaza |
| 16327 | Platte Employee Lot (Ar |
| 16328 | Platte Employee Lot (Sb |
| 16342 | US 36 & Table Mesa Station Gate E |
| 16357 | Sable Blvd & 10th Ave |
| 16358 | Sable Blvd & 10th Ave |
| 16359 | Sable Blvd & 12th Ave |
| 16360 | Sable Blvd & 12th Ave |
| 16364 | Sable Blvd & 13th Ave |
| 16365 | 1400 Block Sable Blvd |
| 16366 | 1400 Block Sable Blvd |
| 16370 | Sable Blvd & 4th Ave |
| 16371 | Sable Blvd & 4th Ave |
| 16372 | Sable Blvd & 6th Ave |
| 16373 | Sable Blvd & 6th Ave |
| 16377 | S Sable Blvd & Alameda Ave |
| 16378 | S Sable Blvd & Alameda Ave |
| 16380 | S Sable Blvd & Ellsworth Ave |
| 16381 | S Sable Blvd & Ellsworth Ave |
| 16382 | S Sable Blvd & Centrepoint Dr |
| 16383 | Sable Blvd & Colfax Ave |
| 16384 | S Sable Blvd & Colorado Dr |
| 16385 | S Sable Blvd & Colorado Dr |
| 16387 | S Sable Blvd & Exposition Ave |
| 16388 | S Sable Blvd & Florida Ave |
| 16389 | S Sable Blvd & Florida Ave |
| 16390 | Sable Blvd & 2nd Ave |
| 16391 | Sable Blvd & 2nd Ave |
| 16392 | S Sable Blvd & Iliff Ave |
| 16393 | S Sable Blvd & Gunnison Pl |
| 16394 | S Sable Blvd & Gunnison Pl |
| 16395 | S Sable Blvd & Jewell Ave |
| 16396 | S Sable Blvd & Jewell Ave |
| 16398 | S Sable Blvd & Kentucky Dr |
| 16399 | S Sable Blvd & Security Dr |
| 16400 | S Sable Blvd & Arkansas Dr |
| 16402 | S Sable Blvd & Mississippi Ave |
| 16403 | S Sable Blvd & Mississippi Ave |
| 16404 | S Sable Blvd & Pacific Pl |
| 16405 | S Sable Blvd & Pacific Pl |
| 16407 | S Sable Blvd & Tennessee Ave |
| 16408 | S Sable Blvd & Tennessee Ave |
| 16418 | Santa Fe Dr & W 11th Ave |
| 16420 | Santa Fe Dr & W 13th Ave |
| 16421 | Santa Fe Dr & W 8th Ave |
| 16430 | S Santa Fe Dr & W County Line Rd |
| 16444 | Sheridan Blvd & W 10th Ave |
| 16445 | Sheridan Blvd & W 10th Ave |
| 16450 | Sheridan Blvd & W 13th Ave |
| 16452 | Sheridan Blvd & W 17th Ave |
| 16453 | Sheridan Blvd & W 17th Ave |
| 16455 | Sheridan Blvd & W 1st Ave |
| 16456 | Sheridan Blvd & W 1st Ave |
| 16457 | Sheridan Blvd & W 20th Ave |
| 16458 | Sheridan Blvd & W 20th Ave |
| 16459 | Sheridan Blvd & W 24th Ave |
| 16460 | Sheridan Blvd & W 24th Ave |
| 16461 | Sheridan Blvd & W 26th Ave |
| 16462 | Sheridan Blvd & W 26th Ave |
| 16463 | Sheridan Blvd & W 29th Ave |
| 16464 | Sheridan Blvd & W 29th Ave |
| 16465 | Sheridan Blvd & W 2nd Ave |
| 16466 | Sheridan Blvd & W 32nd Ave |
| 16467 | Sheridan Blvd & W 32nd Ave |
| 16468 | Sheridan Blvd & W 35th Ave |
| 16469 | Sheridan Blvd & W 35th Ave |
| 16470 | Sheridan Blvd & W 38th Ave |
| 16471 | Sheridan Blvd & W 38th Ave |
| 16473 | Sheridan Blvd & W 2nd Ave |
| 16474 | Sheridan Blvd & W 41st Ave |
| 16475 | Sheridan Blvd & W 41st Ave |
| 16476 | Sheridan Blvd & W 44th Ave |
| 16477 | Sheridan Blvd & W 48th Ave |
| 16479 | Sheridan Blvd & 49th Ave |
| 16480 | Sheridan Blvd & W 5th Ave |
| 16481 | Sheridan Blvd & W 52nd Ave |
| 16482 | Sheridan Blvd & W 52nd Ave |
| 16483 | Sheridan Blvd & W 53rd Ave |
| 16484 | Sheridan Blvd & W 53rd Ave |
| 16487 | Sheridan Blvd & W Ralston Rd |
| 16488 | Sheridan Blvd & W Ralston Rd |
| 16489 | Sheridan Blvd & W 5th Ave |
| 16491 | Sheridan Blvd & W 60th Ave |
| 16492 | Sheridan Blvd & W 60th Ave |
| 16493 | Sheridan Blvd & W 62nd Ave |
| 16494 | Sheridan Blvd & W 62nd Ave |
| 16495 | Sheridan Blvd & W 64th Ave |
| 16496 | Sheridan Blvd & W 64th Ave |
| 16497 | Sheridan Blvd & W 68th Ave |
| 16498 | Sheridan Blvd & W 68th Ave |
| 16499 | Sheridan Blvd & W 72nd Ave |
| 16500 | Sheridan Blvd & W 72nd Ave |
| 16504 | Sheridan Blvd & W 76th Ave |
| 16508 | S Sheridan Blvd & W Hampden Ave |
| 16509 | Sheridan Blvd & W 8th Ave |
| 16510 | Sheridan Blvd & W 80th Ave |
| 16511 | Sheridan Blvd & W 80th Ave |
| 16514 | Sheridan Blvd & W 82nd Pl |
| 16515 | Sheridan Blvd & W 82nd Pl |
| 16517 | Sheridan Blvd & W 84th Ave |
| 16518 | Sheridan Blvd & W 84th Ave |
| 16519 | Sheridan Blvd & Turnpike Dr |
| 16520 | Sheridan Blvd & Turnpike Dr |
| 16522 | Sheridan Blvd & W 88th Ave |
| 16527 | Sheridan Blvd & W 92nd Ave |
| 16535 | S Sheridan Blvd & W Alameda Ave |
| 16536 | S Sheridan Blvd & W Alameda Ave |
| 16537 | S Sheridan Blvd & W Dakota Ave |
| 16538 | S Sheridan Blvd & W Alaska Pl |
| 16541 | S Sheridan Blvd & W Bates Ave |
| 16542 | S Sheridan Blvd & W Bates Ave |
| 16543 | S Sheridan Blvd & W Bayaud Ave |
| 16544 | S Sheridan Blvd & W Bayaud Ave |
| 16545 | S Sheridan Blvd & W Center Ave |
| 16546 | Sheridan Blvd & W Colfax Ave |
| 16547 | Sheridan Blvd & W Colfax Ave |
| 16548 | S Sheridan Blvd & W Cornell Ave |
| 16549 | S Sheridan Blvd & W Cornell Ave |
| 16550 | S Sheridan Blvd & W Custer Pl |
| 16551 | S Sheridan Blvd & W Dartmouth Ave |
| 16552 | S Sheridan Blvd & W Dartmouth Ave |
| 16553 | S Sheridan Blvd & W Evans Ave |
| 16554 | S Sheridan Blvd & W Evans Ave |
| 16555 | S Sheridan Blvd & W Gill Pl |
| 16556 | S Sheridan Blvd & W Florida Ave |
| 16557 | S Sheridan Blvd & W Florida Ave |
| 16559 | S Sheridan Blvd & W Jewell Ave |
| 16560 | S Sheridan Blvd & W Jewell Ave |
| 16561 | S Sheridan Blvd & W Kentucky Ave |
| 16562 | S Sheridan Blvd & W Kentucky Ave |
| 16564 | S Sheridan Blvd & W Lakeridge Rd |
| 16565 | S Sheridan Blvd & W Lakeridge Rd |
| 16568 | S Sheridan Blvd & W Louisiana Ave |
| 16569 | S Sheridan Blvd & W Louisiana Ave |
| 16570 | S Sheridan Blvd & W Mexico Ave |
| 16571 | S Sheridan Blvd & W Mississippi Ave |
| 16572 | S Sheridan Blvd & Morrison Rd |
| 16573 | S Sheridan Blvd & W Ohio Ave |
| 16574 | S Sheridan Blvd & S Zenobia Way |
| 16578 | S Sheridan Blvd & W Vassar Ave |
| 16579 | S Sheridan Blvd & W Iliff Dr |
| 16580 | S Sheridan Blvd & W Warren Ave |
| 16581 | S Sheridan Blvd & W Warren Ave |
| 16582 | S Sheridan Blvd & W Yale Ave |
| 16583 | S Sheridan Blvd & W Yale Ave |
| 16589 | Simms St & W 8th Ave |
| 16590 | Simms St & W Colfax Ave |
| 16593 | Simms St & W Collins Ave |
| 16594 | Simms St & W Katherine Ave |
| 16605 | Smith Rd & Holly St |
| 16607 | Smith Rd & Kearney St |
| 16608 | Smith Rd & Kearney St |
| 16612 | Smith Rd & Magnolia St |
| 16613 | Smith Rd & Monaco Pkwy |
| 16614 | Smith Rd & Newport St |
| 16615 | Smith Rd & Oneida St |
| 16629 | Spine Rd & 63rd St |
| 16630 | Spine Rd & Lookout Rd |
| 16631 | Spine Rd & Williams Fork Trail |
| 16652 | Steele St & 49th Ave |
| 16653 | Steele St & 49th Ave |
| 16654 | Steele St & 50th Ave |
| 16655 | Steele St & 50th Ave |
| 16656 | Steele St & Ellsworth Ave |
| 16660 | Stout St & 21st St |
| 16661 | Stout St & Park Ave |
| 16662 | Stout St & 25th St |
| 16663 | Stout St & 27th St |
| 16664 | Stout St & 29th St |
| 16679 | Iliff Ave & S Quebec St |
| 16680 | Table Mesa Dr & 39th St |
| 16681 | Table Mesa Dr & 40th St |
| 16682 | Table Mesa Dr & S 43rd St |
| 16683 | Table Mesa Dr & S 42nd St |
| 16685 | Table Mesa Dr & Tantra Dr |
| 16686 | Table Mesa Dr & S Broadway |
| 16688 | Table Mesa Dr & Colby Dr |
| 16691 | Table Mesa Dr & Harvard Ln |
| 16694 | Table Mesa Dr & Moorhead Ave |
| 16698 | S Tamarac Dr & Eastman Ave |
| 16699 | S Tamarac Dr & Eastman Ave |
| 16700 | S Tamarac Dr & Hampden Ave |
| 16708 | Tejon St & W 32nd Ave |
| 16709 | Tejon St & W 32nd Ave |
| 16710 | Tejon St & W 34th Ave |
| 16711 | Tejon St & W 34th Ave |
| 16712 | Tejon St & W 36th Ave |
| 16713 | Tejon St & W 36th Ave |
| 16714 | Tejon St & W 38th Ave |
| 16715 | Tejon St & W 38th Ave |
| 16716 | Tejon St & W 41st Ave |
| 16717 | Tejon St & W 41st Ave |
| 16718 | Tejon St & W 44th Ave |
| 16733 | Teller St & W 1st Ave |
| 16737 | S Teller St & W Bayaud Ave |
| 16738 | S Teller St & W Archer Pl |
| 16739 | S Teller St & W Cedar Ave |
| 16740 | S Teller St & W Cedar Ave |
| 16741 | Tennessee Ave & S Jersey St |
| 16742 | Tennessee Ave & S Jersey St |
| 16754 | Colfax Ave & Tower Rd |
| 16756 | S Troy St & Kansas Pl |
| 16758 | S Troy St & Mississippi Ave |
| 16765 | Tulsa Ct & Albrook Dr |
| 16767 | Andrews Dr & Tulsa Ct |
| 16768 | Tulsa Ct & Elk Pl |
| 16769 | Tulsa Ct & Elk Pl |
| 16772 | Union Blvd & W 2nd Pl |
| 16773 | Union Blvd & W 2nd Pl |
| 16775 | Union Blvd & W 4th Ave |
| 16779 | S Union Blvd & W Alameda Ave |
| 16782 | S Union Blvd & W Cedar Dr |
| 16788 | S Union Blvd & W Ellsworth Ave |
| 16789 | Union Blvd & W Ellsworth Ave |
| 16790 | Josephine St & 1st Ave |
| 16791 | University Blvd & 1st Ave |
| 16792 | Josephine St & 3rd Ave |
| 16793 | University Blvd & 3rd Ave |
| 16794 | University Blvd & 4th Ave |
| 16795 | Josephine St & 4th Ave |
| 16801 | S University Blvd & Alameda Ave |
| 16802 | S University Blvd & Alameda Ave |
| 16803 | S University Blvd & Arapahoe Rd |
| 16804 | S University Blvd & Arapahoe Rd |
| 16805 | S University Blvd & Bates Ave |
| 16806 | S University Blvd & Bates Ave |
| 16807 | S University Blvd & Belleview Ave |
| 16808 | S University Blvd & Belleview Ave |
| 16812 | S University Blvd & Cherry Hills Dr |
| 16813 | S University Blvd & Cherry Hills Dr |
| 16814 | University Blvd & Cherry Creek North Dr |
| 16819 | S University Blvd & Crabtree Dr |
| 16820 | S University Blvd & Cresthill Ave |
| 16821 | S University Blvd & Dartmouth Ave |
| 16822 | S University Blvd & Dartmouth Ave |
| 16824 | S University Blvd & Dry Creek Rd |
| 16826 | S University Blvd & Commons Ave |
| 16827 | S University Blvd & S Elizabeth Way |
| 16828 | S University Blvd & S Elizabeth Way |
| 16829 | S University Blvd & Euclid Ave |
| 16830 | S University Blvd & Euclid Ave |
| 16831 | S University Blvd & Evans Ave |
| 16832 | S University Blvd & Evans Ave |
| 16833 | S University Blvd & Exposition Ave |
| 16834 | S University Blvd & Exposition Ave |
| 16835 | S University Blvd & Florida Ave |
| 16836 | S University Blvd & Florida Ave |
| 16837 | S University Blvd & Floyd Ave |
| 16838 | S University Blvd & Floyd Ave |
| 16839 | S University Blvd & Garden Ln |
| 16840 | S University Blvd & Garden Ln |
| 16841 | S University Blvd & Geddes Ave |
| 16842 | S University Blvd & Geddes Ave |
| 16843 | S University Blvd & Hampden Ave |
| 16844 | S University Blvd & Hampden Ave |
| 16845 | S University Blvd & Harvard Ave |
| 16849 | S University Blvd & Iliff Ave |
| 16850 | S University Blvd & Wesley Ave |
| 16853 | S University Blvd & Buchtel Blvd |
| 16854 | S University Blvd & Jewell Ave |
| 16855 | S University Blvd & Kentucky Ave |
| 16856 | S University Blvd & Kentucky Ave |
| 16857 | S University Blvd & Louisiana Ave |
| 16858 | S University Blvd & Louisiana Ave |
| 16859 | S University Blvd & Mississippi Ave |
| 16860 | S University Blvd & Mississippi Ave |
| 16862 | S University Blvd & Orchard Rd |
| 16863 | S University Blvd & Orchard Rd |
| 16864 | S University Blvd & Quincy Ave |
| 16865 | S University Blvd & Quincy Ave |
| 16866 | S University Blvd & Cherryridge Rd |
| 16871 | S University Blvd & Virginia Ave |
| 16872 | S University Blvd & Virginia Ave |
| 16873 | S University Blvd & Weaver Ave |
| 16874 | S University Blvd & Weaver Ave |
| 16877 | S University Blvd & Yale Ave |
| 16878 | S University Blvd & Yale Ave |
| 16883 | Ura Ln & W 102nd Ave |
| 16884 | Ura Ln & W 101st Cir |
| 16885 | Ura Ln & W 103rd Ave |
| 16886 | Ura Ln & W 103rd Ave |
| 16887 | Ura Ln & W 104th Ave |
| 16888 | Ura Ln & W 104th Ave |
| 16918 | Valmont Rd & 30th St |
| 16919 | Valmont Rd & 34th St |
| 16920 | Valmont Rd & 34th St |
| 16921 | Valmont Rd & Centergreen Ct |
| 16922 | Valmont Rd & Centergreen Ct |
| 16923 | Valmont Rd & Sterling Cir |
| 16924 | Valmont Rd & Sterling Dr |
| 16925 | Valmont Rd & Minshal Dr |
| 16926 | Valmont Rd & Airport Rd |
| 16927 | Valmont Rd & Airport Rd |
| 16929 | Valmont Rd & Kings Ridge Blvd |
| 16930 | Valmont Rd & Kings Ridge Blvd |
| 16936 | Vine St & Rowena St |
| 16937 | Vine St & Rowena St |
| 16938 | Boulder Technical Education Center |
| 16940 | Wadsworth Blvd & W 10th Ave |
| 16941 | Wadsworth Blvd & W 10th Ave |
| 16943 | Wadsworth Blvd & W 13th Ave |
| 16944 | Wadsworth Blvd & W 17th Ave |
| 16945 | Wadsworth Blvd & W 17th Ave |
| 16946 | Wadsworth Blvd & W 1st Ave |
| 16947 | Wadsworth Blvd & W 1st Ave |
| 16948 | Wadsworth Blvd & W 20th Ave |
| 16949 | Wadsworth Blvd & W 20th Ave |
| 16950 | Wadsworth Blvd & W 23rd Ave |
| 16951 | Wadsworth Blvd & W 26th Ave |
| 16952 | Wadsworth Blvd & W 26th Ave |
| 16953 | Wadsworth Blvd & W 29th Ave |
| 16954 | Wadsworth Blvd & W 29th Ave |
| 16959 | Wadsworth Blvd & W 32nd Ave |
| 16960 | Wadsworth Blvd & W 32nd Ave |
| 16961 | Wadsworth Blvd & W 34th Ave |
| 16962 | Wadsworth Blvd & W 35th Ave |
| 16963 | Wadsworth Blvd & W 38th Ave |
| 16964 | Wadsworth Blvd & W 38th Ave |
| 16965 | Wadsworth Blvd & W 41st Ave |
| 16966 | Wadsworth Blvd & W 41st Ave |
| 16967 | Wadsworth Blvd & W 44th Ave |
| 16968 | Wadsworth Blvd & W 44th Ave |
| 16970 | Wadsworth Blvd & W 45th Pl |
| 16971 | Wadsworth Blvd & W 45th Pl |
| 16972 | Wadsworth Blvd & W 48th Ave |
| 16973 | Wadsworth Blvd & W 46th Ave |
| 16974 | Wadsworth Blvd & W 4th Ave |
| 16976 | Wadsworth Blvd & W 52nd Ave |
| 16983 | 5700 Block S Wadsworth Blvd |
| 16985 | Wadsworth Blvd & W 5th Ave |
| 16989 | Wadsworth Blvd & W 62nd Pl |
| 16991 | Wadsworth Bypass & W 64th Ave |
| 16992 | Wadsworth Blvd & W 64th Ave |
| 16994 | Wadsworth Blvd & W 65th Ave |
| 16995 | Wadsworth Blvd & W 66th Ave |
| 16996 | Wadsworth Blvd & W 68th Ave |
| 16997 | Wadsworth Blvd & W 68th Ave |
| 16998 | Wadsworth Blvd & W 69th Pl |
| 16999 | Wadsworth Blvd & W 69th Pl |
| 17000 | Wadsworth Blvd & W 72nd Ave |
| 17001 | Wadsworth Blvd & W 72nd Ave |
| 17002 | Wadsworth Blvd & W 74th Ave |
| 17003 | Wadsworth Blvd & W 74th Ave |
| 17004 | Wadsworth Blvd & W 75th Ave |
| 17005 | Wadsworth Blvd & W 75th Ave |
| 17006 | Wadsworth Blvd & W 76th Ave |
| 17007 | Wadsworth Blvd & W 76th Ave |
| 17008 | Wadsworth Blvd & W 77th Dr |
| 17009 | Wadsworth Blvd & Vance Dr |
| 17010 | Wadsworth Blvd & W 80th Ave |
| 17011 | Wadsworth Blvd & W 80th Ave |
| 17013 | Wadsworth Blvd & W 87th Dr |
| 17014 | Wadsworth Blvd & W 87th Dr |
| 17015 | Wadsworth Blvd & W 88th Ave |
| 17016 | Wadsworth Blvd & W 88th Ave |
| 17017 | Wadsworth Blvd & W 90th Ave |
| 17018 | Wadsworth Blvd & W 90th Ave |
| 17021 | S Wadsworth Blvd & W Amherst Ave |
| 17022 | S Wadsworth Blvd & W Amherst Ave |
| 17023 | S Wadsworth Blvd & W Alameda Ave |
| 17024 | S Wadsworth Blvd & W Bayaud Ave |
| 17025 | S Wadsworth Blvd & W Bayaud Ave |
| 17026 | S Wadsworth Blvd & W Belleview Ave |
| 17027 | S Wadsworth Blvd & W Belleview Ave |
| 17036 | Wadsworth Blvd & W Colfax Ave |
| 17037 | Wadsworth Blvd & W Colfax Ave |
| 17041 | S Wadsworth Blvd & W Dartmouth Ave |
| 17042 | S Wadsworth Blvd & W Dartmouth Ave |
| 17046 | S Wadsworth Blvd & W Eastman Pl |
| 17047 | S Wadsworth Blvd & W Eastman Pl |
| 17048 | S Wadsworth Blvd & W Evans Ave |
| 17049 | S Wadsworth Blvd & W Evans Ave |
| 17052 | S Wadsworth Blvd & W Florida Ave |
| 17053 | S Wadsworth Blvd & W Florida Ave |
| 17054 | S Wadsworth Blvd & W Girton Ave |
| 17055 | S Wadsworth Blvd & W Girton Ave |
| 17056 | S Wadsworth Blvd & US 285 |
| 17060 | Wadsworth Blvd & Highland Dr |
| 17061 | Wadsworth Blvd & Highland Dr |
| 17063 | S Wadsworth Blvd & W Jefferson Ave |
| 17064 | S Wadsworth Blvd & W Jefferson Ave |
| 17065 | S Wadsworth Blvd & W Jewell Ave |
| 17066 | S Wadsworth Blvd & W Colorado Dr |
| 17067 | S Wadsworth Blvd & W Jewell Ave |
| 17068 | S Wadsworth Blvd & W Bails Ave |
| 17071 | S Wadsworth Blvd & W Kentucky Ave |
| 17072 | S Wadsworth Blvd & W Kentucky Ave |
| 17073 | S Wadsworth Blvd & W Layton Ave |
| 17075 | S Wadsworth Blvd & W Layton Ave |
| 17076 | S Wadsworth Blvd & W Louisiana Ave |
| 17077 | S Wadsworth Blvd & W Louisiana Ave |
| 17078 | S Wadsworth Blvd & W Mansfield Ave |
| 17079 | S Wadsworth Blvd & W Mansfield Ave |
| 17080 | Wadsworth Blvd & W 62nd Ave |
| 17081 | S Wadsworth Blvd & W Mexico Pl |
| 17082 | S Wadsworth Blvd & W Mississippi Ave |
| 17083 | S Wadsworth Blvd & W Mississippi Ave |
| 17084 | S Wadsworth Blvd & Morrison Rd |
| 17085 | S Wadsworth Blvd & Morrison Rd |
| 17087 | S Wadsworth Blvd & W Ohio Ave |
| 17088 | S Wadsworth Blvd & W Oxford Dr |
| 17089 | S Wadsworth Blvd & W Oxford Dr |
| 17094 | Wadsworth Blvd & Pikeview Ct |
| 17096 | Wadsworth Blvd & Pomona Dr |
| 17097 | Wadsworth Blvd & Pomona Dr |
| 17099 | S Wadsworth Blvd & W Quincy Ave |
| 17100 | S Wadsworth Blvd & W Quincy Ave |
| 17106 | S Wadsworth Blvd & W Vassar Ave |
| 17107 | S Wadsworth Blvd & W Vassar Ave |
| 17108 | S Wadsworth Blvd & W Woodard Dr |
| 17109 | S Wadsworth Blvd & W Yale Ave |
| 17110 | S Wadsworth Blvd & W Yale Ave |
| 17113 | Walnut St & 18th St |
| 17115 | Walnut St & 20th St |
| 17116 | Walnut St & 20th St |
| 17119 | Walnut St & 38th St |
| 17120 | Walnut St & 40th St |
| 17124 | Ward Rd & W 60th Ave |
| 17125 | Ward Rd & W 60th Ave |
| 17126 | Ward Rd & W 61st Ave |
| 17127 | Ward Rd & W 61st Ave |
| 17128 | Ward Rd & W 62nd Ave |
| 17129 | Ward Rd & W 62nd Ave |
| 17131 | Ward Rd & W 64th Ave |
| 17149 | Washington Ave & 19th St |
| 17155 | Washington St & 104th Ave |
| 17157 | Washington St & 105th Pl |
| 17159 | Washington St & Washington Way |
| 17161 | Washington St & 112th Ave |
| 17162 | Washington St & 112th Ave |
| 17166 | Washington St & 20th Ave |
| 17167 | Washington St & 45th Ave |
| 17168 | Washington St & 45th Ave |
| 17169 | Washington St & 47th Ave |
| 17170 | Washington St & 47th Ave |
| 17173 | Washington St & 50th Ave |
| 17174 | Washington St & 50th Ave |
| 17175 | Washington St & 51st Ave |
| 17176 | Washington St & 51st Ave |
| 17177 | 5300 Block Washington St |
| 17178 | 5300 Block Washington St |
| 17179 | Washington St & 56th Ave |
| 17180 | Washington St & 56th Ave |
| 17181 | Washington St & 58th Ave |
| 17182 | Washington St & 58th Ave |
| 17183 | 6000 Block Washington St |
| 17184 | 6000 Block Washington St |
| 17185 | Washington St & 62nd Ave |
| 17186 | Washington St & 62nd Ave |
| 17187 | Washington St & 64th Ave |
| 17188 | Washington St & 64th Ave |
| 17189 | Washington St & 66th Ave |
| 17190 | Washington St & 66th Ave |
| 17191 | Washington St & Hwy 224 |
| 17192 | Washington St & Hwy 224 |
| 17193 | Washington St & 73rd Ave |
| 17195 | Washington St & 76th Ave |
| 17197 | Washington St & 78th Pl |
| 17198 | Washington St & 80th Ave |
| 17199 | Washington St & 83rd Dr |
| 17200 | Washington St & 84th Ave |
| 17202 | Washington St & 85th Ave |
| 17203 | Washington St & Sheldon Dr |
| 17205 | Washington St & 88th Ave |
| 17206 | Washington St & 88th Ave |
| 17210 | 8900 Block Washington St |
| 17211 | Washington St & 78th Ave |
| 17214 | Washington St & Coronado Pkwy |
| 17216 | Washington St & Eppinger Blvd |
| 17217 | Washington St & Explorador Calle |
| 17218 | Washington St & Garland Dr |
| 17219 | Washington St & Garland Dr |
| 17222 | Washington St & Malley Dr |
| 17224 | Washington St & Muriel Dr |
| 17225 | Washington St & Muriel Dr |
| 17227 | Washington St & Russell Blvd |
| 17228 | Washington St & Russell Blvd |
| 17232 | S Webster St & W Bates Ave |
| 17233 | S Webster St & W Amherst Ave |
| 17234 | S Webster St & W Dartmouth Ave |
| 17235 | S Webster St & W Dartmouth Ave |
| 17237 | S Webster St & W Yale Ave |
| 17309 | Yale Ave & S Dahlia St |
| 17310 | Yale Ave & S Dahlia St |
| 17314 | W Yale Ave & S Federal Blvd |
| 17315 | Yale Ave & S Forest St |
| 17321 | Yale Ave & S Holly St |
| 17322 | W Yale Ave & S Hooker St |
| 17323 | W Yale Ave & S Irving St |
| 17324 | Yale Ave & S Hudson St |
| 17325 | Yale Ave & S Hudson St |
| 17329 | Yale Ave & S Jersey St |
| 17330 | W Yale Ave & S Knox Ct |
| 17331 | W Yale Ave & S Knox Ct |
| 17332 | Yale Ave & S Locust St |
| 17333 | Yale Ave & S Krameria St |
| 17341 | W Yale Ave & S Lowell Blvd |
| 17342 | W Yale Ave & S Lowell Blvd |
| 17343 | Yale Ave & S Monaco Pkwy |
| 17344 | Yale Ave & S Monaco Pkwy |
| 17345 | W Yale Ave & S Newton St |
| 17346 | W Yale Ave & S Newton St |
| 17347 | Yale Ave & S Norman Ct |
| 17348 | Yale Ave & S Norman Ct |
| 17351 | Yale Ave & S Oneida St |
| 17352 | Yale Ave & S Oneida St |
| 17353 | Yale Ave & S Peoria St |
| 17354 | W Yale Ave & S Perry St |
| 17355 | W Yale Ave & S Perry St |
| 17356 | Yale Ave & Racine Ct |
| 17357 | Yale Ave & Racine Ct |
| 17358 | W Yale Ave & S Raleigh St |
| 17361 | Yale Ave & S Ursula St |
| 17362 | Yale Ave & S Ursula St |
| 17363 | Yale Ave & S Vaughn Way |
| 17366 | W Yale Ave & S Wadsworth Blvd |
| 17367 | W Yale Ave & S Webster St |
| 17368 | Yale Ave & S Wheeling Way |
| 17371 | Yale Ave & S Xanadu Way |
| 17372 | Yale Ave & S Xanadu Way |
| 17379 | Yarmouth Ave & 17th St |
| 17381 | Yarmouth Ave & Broadway |
| 17382 | Yarmouth Ave & 19th St |
| 17384 | York St & 9th Ave |
| 17385 | York St & 12th Ave |
| 17386 | York St & 13th Ave |
| 17387 | York St & 17th Ave |
| 17388 | York St & 18th Ave |
| 17390 | York St & 21st Ave |
| 17391 | York St & 21st Ave |
| 17392 | York St & 23rd Ave |
| 17393 | York St & 23rd Ave |
| 17394 | York St & 26th Ave |
| 17395 | York St & 26th Ave |
| 17396 | York St & 28th Ave |
| 17397 | York St & 28th Ave |
| 17398 | York St & 30th Ave |
| 17399 | York St & 30th Ave |
| 17400 | York St & 31st Ave |
| 17401 | York St & Bruce Randolph Ave |
| 17402 | York St & Bruce Randolph Ave |
| 17403 | York St & 36th Ave |
| 17404 | York St & 36th Ave |
| 17405 | York St & 38th Ave |
| 17406 | York St & 38th Ave |
| 17407 | York St & 40th Ave |
| 17408 | York St & 43rd Ave |
| 17409 | York St & 45th Ave |
| 17410 | York St & 6th Ave |
| 17412 | York St & 8th Ave |
| 17415 | York St & Colfax Ave |
| 17418 | York St & MLK Blvd |
| 17419 | York St & MLK Blvd |
| 17430 | S Yosemite St & Arapahoe Rd |
| 17443 | S Yosemite St & Mansfield Ave |
| 17444 | S Yosemite St & Nassau Ave |
| 17445 | S Yosemite St & Nassau Ave |
| 17447 | S Yosemite St & Oxford Dr |
| 17448 | S Yosemite St & Oxford Dr |
| 17451 | S Yosemite St & Peakview Ave |
| 17452 | S Yosemite St & Radcliff Ave |
| 17453 | S Yosemite St & Tufts Ave |
| 17454 | S Yosemite St & Tufts Ave |
| 17455 | S Yosemite St & Union Ave |
| 17459 | S Yosemite St & S Xeric Way |
| 17473 | Zuni St & W 27th Ave |
| 17474 | Zuni St & W 28th Ave |
| 17485 | Alpine St & Yew Ct |
| 17486 | Alpine St & Verdant Cir |
| 17488 | E 17th Ave & Lashley St |
| 17490 | Alpine St & Independence Dr |
| 17492 | 21st Ave & Vivian St |
| 17522 | S Pierson St & W Jewell Ave |
| 17534 | W Bowles Ave & S Holland Way |
| 17536 | Hover St & 17th Ave |
| 17537 | Mountain View Ave & Spencer St |
| 17538 | Francis St & 11th Ave |
| 17541 | 21st Ave & Terry St  {2nd Pass} |
| 17542 | 21st Ave & Squires St |
| 17546 | Main St & 21st Ave |
| 17561 | 21st Ave & Pratt St |
| 17573 | Ken Pratt Blvd & S Bowen St |
| 17577 | W Bowles Ave & S Kipling St |
| 17581 | W Bowles Ave & S Estes St |
| 17582 | W Bowles Ave & S Flower St |
| 17583 | W Bowles Ave & W Cross Dr |
| 17584 | W Bowles Ave & S Holland Way |
| 17593 | S Wheeling Way & S Uvalda St |
| 17594 | S Wheeling Way & Louisiana Ave |
| 17596 | S Potomac St & Arkansas Ave |
| 17597 | S Potomac St & Arkansas Ave |
| 17599 | S Wheeling Way & Louisiana Ave |
| 17600 | S Wheeling Way & S Uvalda St |
| 17601 | S Potomac St & Mississippi Ave |
| 17609 | S Broadway & W Fremont Ave |
| 17610 | S Broadway  & Geddes Ave |
| 17611 | S Broadway & Mineral Ave |
| 17621 | Hampden Ave & S Chambers Rd |
| 17623 | Hampden Ave & S Kalispell St |
| 17624 | Hampden Ave & S Laredo St |
| 17625 | Hampden Ave & S Nucla St |
| 17626 | S Buckley Rd & Hampden Ave |
| 17627 | S Buckley Rd & Kenyon Dr |
| 17628 | S Buckley Rd & Kent Dr |
| 17630 | S Buckley Rd & Mansfield Ave |
| 17631 | S Buckley Rd & Kent Dr |
| 17632 | S Buckley Rd & Jefferson Ave |
| 17634 | S Main St & Quebec Ave |
| 17635 | S Main St & Quail St |
| 17636 | S Main St & Jersey Ave |
| 17638 | Main St & 17th Ave |
| 17639 | Main St & 20th Ave |
| 17645 | 21st Ave & Hackberry Cir |
| 17646 | 21st Ave & Sumac St |
| 17657 | 23rd Ave & Gay St |
| 17658 | 23rd Ave & Main St |
| 17659 | Main St & 19th Ave |
| 17660 | S Main St & Jersey Ave |
| 17661 | S Main St & Missouri Ave |
| 17663 | S Collyer St & Quebec Ave |
| 17667 | S Pratt Pkwy & Boston Ave |
| 17677 | Ken Pratt Blvd & S Pratt Pkwy |
| 17678 | Ken Pratt Blvd & S Sherman St |
| 17698 | 15th St & Cleveland Pl |
| 17699 | 15th St & Tremont Pl [ X Stop ] |
| 17700 | 15th St & Glenarm Pl [ Y Stop ] |
| 17701 | 15th St & Welton St [ Z Stop ] |
| 17702 | 15th St & California St [ X Stop ] |
| 17703 | 15th St & Stout St [ Y Stop ] |
| 17704 | 15th St & Champa St [ Z Stop ] |
| 17705 | 15th St & Curtis St [ X Stop ] |
| 17707 | 15th St & Larimer St |
| 17708 | 15th St & Blake St |
| 17711 | 17th St & Welton St [ X Stop ] |
| 17712 | 17th St & California St [ Z Stop ] |
| 17713 | 17th St & Stout St [ Y Stop ] |
| 17714 | 17th St & Champa St [ X Stop ] |
| 17715 | 17th St & Curtis St [ Z Stop ] |
| 17716 | 17th St & Arapahoe St [ Y Stop ] |
| 17717 | 17th St & Lawrence St |
| 17723 | 18th St & Arapahoe St |
| 17730 | Broadway & Cleveland Pl |
| 17731 | Broadway & W Colfax Ave |
| 17732 | California St & 19th St |
| 17733 | California St & 17th St |
| 17740 | Champa St & 15th St |
| 17741 | Champa St & 13th St |
| 17745 | Court Pl & 14th St |
| 17747 | Curtis St & 16th Street |
| 17750 | Larimer St & 19th St |
| 17752 | Lawrence St & 16th Street |
| 17753 | Lawrence St & 18th St |
| 17756 | Market St & 16th Street |
| 17759 | Stout St & 14th St |
| 17760 | Stout St & 16th Street |
| 17761 | Stout St & 18th St |
| 17762 | Stout St & 19th St |
| 17764 | Tremont Pl & 16th Street |
| 17766 | Wazee St & 16th Street |
| 17770 | Broadway & W 11th Ave |
| 17772 | Broadway & W 5th Ave |
| 17773 | Broadway & W 3rd Ave |
| 17774 | Broadway & W 1st Ave |
| 17776 | S Broadway & W Bayaud Ave |
| 17779 | S Lincoln St & Bayaud Ave |
| 17782 | Lincoln St & 5th Ave |
| 17783 | Lincoln St & 9th Ave |
| 17784 | Lincoln St & 11th Ave |
| 17798 | 8th & Coffman PnR Gate C |
| 17802 | S Pratt Pkwy & Delaware Ave |
| 17803 | S Pratt Pkwy & Boston Ave |
| 17806 | Hover St & 15th Ave |
| 17808 | CO 119 & S Sunset St |
| 17809 | Ken Pratt Blvd & S Pratt Pkwy |
| 17826 | W 88th Ave & Garrison St |
| 17834 | 18th St & Blake St |
| 17835 | Blake St & 17th St |
| 17843 | 23rd Ave & Main St |
| 17844 | S Main St & Quebec Ave |
| 17848 | Main St & 21st Ave |
| 17854 | Smith Rd & Quentin St |
| 17855 | Smith Rd & Scranton St |
| 17856 | Smith Rd & Smith Dr |
| 17857 | 30th Ave & Abilene St |
| 17859 | Smith Rd & Scranton St |
| 17862 | Arapahoe Rd & 75th St |
| 17863 | Arapahoe Rd & Park Lake Dr |
| 17864 | Arapahoe Rd & Wicklow St |
| 17870 | 111th St & Cabrini Dr |
| 17871 | N 111th St & Starline Ave |
| 17872 | N Public Rd & W Geneseo St |
| 17873 | S Public Rd & W Chester St |
| 17875 | S Public Rd & W Spaulding St |
| 17878 | Sir Galahad Dr & South Boulder Rd |
| 17881 | Main St & Spruce St |
| 17882 | Main St & Short St |
| 17883 | Main St & Griffith St |
| 17887 | Via Appia & South Boulder Rd |
| 17888 | South Boulder Rd & Washington Ave |
| 17890 | South Boulder Rd & Barcelona Dr |
| 17891 | US 36 & Table Mesa Station Gate C |
| 17892 | Broadway & Pleasant St |
| 17897 | South Boulder Rd & Kennedy Ave |
| 17898 | South Boulder Rd & Washington Ave |
| 17901 | Main St & Griffith St |
| 17902 | Main St & Short St |
| 17903 | Main St & Spruce St |
| 17906 | Sir Galahad Dr & South Boulder Rd |
| 17909 | E Spaulding St & Dove St |
| 17910 | E Spaulding St & S Public Rd |
| 17914 | N 111th St & Starline Ave |
| 17915 | N 111th St & Lucerne Dr |
| 17916 | N 111th St & Beacon Hill Dr |
| 17920 | Arapahoe Rd & Wicklow St |
| 17921 | Arapahoe Rd & Park Lake Dr |
| 17922 | Arapahoe Rd & 75th St |
| 17923 | Arapahoe Rd & 65th St |
| 17928 | Broadway & Arapahoe Ave |
| 17936 | CO 93 & Pine Ridge Rd |
| 17937 | CO 93 & W. 58th Ave |
| 17938 | CO 93 & CO 72 |
| 17939 | CO 93 & Eldorado Springs Rd |
| 17940 | S Broadway & Greenbriar Blvd |
| 17942 | CO 93 & Eldorado Springs Rd |
| 17943 | CO 93 & CO 72 |
| 17944 | CO 93 & W 58th Ave |
| 17945 | CO 93 & Pine Ridge Rd |
| 17951 | W 112th Ave & Ranch Dr |
| 17957 | US 287 & Midway Blvd |
| 17958 | US 287 & W 10th Ave |
| 17962 | Lafayette PnR Gate A |
| 17963 | S Public Rd & E Spaulding St |
| 17964 | S Public Rd & E Chester St |
| 17965 | N Public Rd & E Geneseo St |
| 17968 | Main St & 20th Ave |
| 17969 | Baseline Rd & Crossing Dr |
| 17972 | US 287 & Dillon Rd |
| 17973 | US 287 & W 10th Ave |
| 17985 | Downtown Boulder Station Gate L |
| 17987 | Canyon Blvd & 19th St |
| 17988 | Canyon Blvd & 22nd St |
| 17989 | 28th St & Canyon Blvd |
| 17992 | 28th St & Valmont Rd |
| 17993 | CO 119 & 47th St |
| 17994 | CO 119 & Jay Rd |
| 17996 | CO 119 & CO 52 |
| 18001 | Longmont PnR |
| 18005 | CO 119 & S Airport Rd |
| 18010 | CO 119 & 63rd St |
| 18011 | CO 119 & Jay Rd |
| 18014 | Canyon Blvd & Folsom St |
| 18015 | Canyon Blvd & 22nd St |
| 18016 | Canyon Blvd & 19th St |
| 18018 | Nederland High School |
| 18019 | Eldora Rd & Hwy 72 |
| 18021 | Boulder Canyon Dr & E 3rd St |
| 18023 | CO 119 & Magnolia Dr |
| 18025 | CO 119 & Four Mile Canyon Rd |
| 18027 | CO 119 & Mile Post 35 |
| 18028 | Boulder Canyon Dr & E 3rd St |
| 18030 | Eldora Rd & Hwy 72 |
| 18032 | Eldora Mountain Resort |
| 18044 | South Boulder Rd & Hays Dr |
| 18046 | South Boulder Rd & Barcelona Dr |
| 18047 | W 112th Ave & Raritan St |
| 18050 | W 120th Ave & Pecos St |
| 18065 | W 64th Ave & Oak St |
| 18095 | CO 119 & Niwot Rd PnR |
| 18107 | CO 119 & CO 52 |
| 18196 | W 88th Ave & Dover St |
| 18221 | 29th Ave & Niagara St |
| 18222 | 29th Ave & Newport St |
| 18223 | Exposition Ave & S Sable Blvd |
| 18281 | Smoky Hill Rd & Quincy Ave |
| 18282 | Smoky Hill Rd & Radcliff Dr |
| 18283 | Smoky Hill Rd & S Eagle Cir |
| 18284 | Smoky Hill Rd & S Evanston St |
| 18285 | Smoky Hill Rd & S Chambers Rd |
| 18286 | Smoky Hill Rd & S Shenandoah Way |
| 18292 | Smoky Hill Rd & S Buckley Rd |
| 18293 | Smoky Hill Rd & Wagontrail Pkwy |
| 18294 | Smoky Hill Rd & S Richfield St |
| 18300 | Smoky Hill Rd & S Telluride St |
| 18302 | Smoky Hill Rd & Wagontrail Pkwy |
| 18303 | Smoky Hill Rd & S Buckley Rd |
| 18309 | Smoky Hill Rd & S Shenandoah Way |
| 18310 | Smoky Hill Rd & S Chambers Rd |
| 18311 | Smoky Hill Rd & S Evanston St |
| 18312 | Smoky Hill Rd & Tufts Ave |
| 18315 | 15th St & Platte St |
| 18319 | W 92nd Ave & Pecos St |
| 18320 | W 92nd Ave & Holiday Blvd |
| 18321 | W 92nd Ave & Tejon St |
| 18322 | W 92nd Ave & Holiday Mall |
| 18323 | W 92nd Ave & Bryant Dr |
| 18324 | W 92nd Ave & Camenish St |
| 18325 | W 92nd Ave & Elm Ct |
| 18326 | W 92nd Ave & Federal Blvd |
| 18327 | W 92nd Ave & Grove St |
| 18328 | W 92nd Ave & Irving St |
| 18329 | W 92nd Ave & Lowell Blvd |
| 18330 | W 92nd Ave & Osceola St |
| 18331 | W 92nd Ave & Raleigh St |
| 18332 | W 92nd Ave & Vrain St |
| 18333 | W 92nd Ave & Vrain St |
| 18334 | W 92nd Ave & Stuart St |
| 18335 | W 92nd Ave & Osceola St |
| 18336 | W 92nd Ave & Lowell Blvd |
| 18337 | W 92nd Ave & Lander St |
| 18338 | W 92nd Ave & Grove St |
| 18339 | W 92nd Ave & Federal Blvd |
| 18340 | W 92nd Ave & Elm Ct |
| 18342 | W 92nd Ave & Camenish St |
| 18343 | W 92nd Ave & Holiday Cir |
| 18344 | W 92nd Ave & Tejon St |
| 18345 | W 92nd Ave & Holiday Blvd |
| 18352 | S Garrison St & W Alameda Ave |
| 18353 | S Garrison St & W Virginia Dr |
| 18354 | S Garrison St & W Center Ave |
| 18355 | S Garrison St & W Kentucky Ave |
| 18367 | S Garrison St & W Mississippi Ave |
| 18368 | S Garrison St & W Kentucky Ave |
| 18369 | S Garrison St & W Center Ave |
| 18370 | S Garrison St & W Virginia Dr |
| 18374 | Hampden Ave & Hamilton Dr |
| 18375 | Hampden Ave & S Dawson St |
| 18376 | Hampden Ave & S Eagle St |
| 18377 | Hampden Ave & Hampden Cir W |
| 18378 | S Chambers Rd & Hampden Ave |
| 18379 | S Chambers Rd & Floyd Ave |
| 18380 | S Chambers Rd & Dartmouth Ave |
| 18390 | Hampden Ave & S Buckley Rd |
| 18391 | Hampden Ave & S Nucla Way |
| 18392 | Hampden Ave & S Winston St |
| 18394 | Hampden Ave & S Fairplay Way |
| 18395 | Hampden Ave & S Eagle St |
| 18396 | Hampden Ave & S Dawson St |
| 18397 | Hampden Ave & Hamilton Dr |
| 18400 | Yale Ave & S Abilene St |
| 18412 | Yale Ave & S Cimarron St |
| 18513 | Alameda Ave & S Harrison St |
| 18517 | Eppinger Blvd & Race St |
| 18518 | Eppinger Blvd & Gail Ct |
| 18519 | Eppinger Blvd & Nagel Dr |
| 18524 | Eppinger Blvd & Nagel Dr |
| 18525 | Eppinger Blvd & Myrna Pl |
| 18554 | Wadsworth Pkwy & Metro Airport Ave |
| 18589 | Alameda Ave & S Chambers Rd |
| 18590 | Alameda Ave & S Kalispell Way |
| 18591 | Alameda Ave & S Memphis Way |
| 18593 | Alameda Ave & S Memphis Way |
| 18594 | Alameda Ave & S Kalispell Way |
| 18610 | W 38th Ave & Vallejo St |
| 18612 | S Cherry St & Tennessee Ave |
| 18617 | Hoffman Blvd & Del Mar Cir |
| 18618 | Hoffman Blvd & Revere St |
| 18619 | Hoffman Blvd & Tucson St |
| 18620 | Hoffman Blvd & Victor St |
| 18621 | Hoffman Blvd & Xapary St |
| 18622 | Potomac St & Hoffman Blvd |
| 18623 | Potomac St & 10th Ave |
| 18624 | 700 Block Potomac St |
| 18625 | Potomac St & Parkview Dr |
| 18630 | Potomac St & Parkview Dr |
| 18653 | 7800 Block Union Ave |
| 18654 | Tufts Ave & S DTC Blvd |
| 18657 | Quincy Ave & S Fraser St |
| 18659 | 7800 Block Union Ave |
| 18666 | Kansas Pl & S Troy St |
| 18671 | Alameda & Havana PnR |
| 18672 | Nine Mile Station Gate A |
| 18673 | Southmoor Station Gate B |
| 18675 | Wadsworth & Hampden PnR |
| 18681 | Thornton PnR Gate C |
| 18685 | US 36 & Sheridan Station Gate A |
| 18689 | W 58th Ave & Garrison St |
| 18691 | W 58th Ave & Estes St |
| 18692 | W 58th Ave & Carr St |
| 18693 | W 58th Ave & Allison St |
| 18718 | Canyon Blvd & Pearl St |
| 18723 | W 58th Ave & Wadsworth Blvd |
| 18724 | W 58th Ave & Allison St |
| 18726 | W 58th Ave & Estes St |
| 18728 | W 58th Ave & Garrison St |
| 18729 | W 58th Ave & Holland St |
| 18730 | 9800 Block W 58th Ave |
| 18735 | Albrook Dr & Tulsa Ct |
| 18736 | Albrook Dr & Crown Blvd |
| 18737 | Albrook Dr & Anaheim Ct |
| 18738 | 44th Ave & Davenport Way |
| 18739 | 44th Ave & Andrews Dr |
| 18740 | 46th Ave & Andrews Dr |
| 18742 | 46th Ave & Fairplay Way |
| 18743 | 46th Ave & Freeport Way |
| 18744 | 46th Ave & Fullerton Ct |
| 18751 | Sable Blvd & 28th Ave |
| 18752 | Sable Blvd & 25th Ave |
| 18753 | Sable Blvd & 23rd Ave |
| 18754 | Sable Blvd & Montview Blvd |
| 18755 | Sable Blvd & Evergreen Ave |
| 18757 | Colfax Ave & Sable Blvd |
| 18758 | Colfax Ave & Altura Blvd |
| 18760 | Chambers Rd & 10th Ave |
| 18761 | Chambers Rd & 8th Ave |
| 18762 | Chambers Rd & 6th Ave |
| 18766 | S Chambers Rd & Exposition Ave |
| 18767 | S Chambers Rd & Ohio Ave |
| 18768 | S Chambers Rd & Fraser Way |
| 18769 | S Chambers Rd & Iliff Ave |
| 18770 | Yale Ave & S Elkhart St |
| 18777 | S Chambers Rd & Mississippi Ave |
| 18778 | S Chambers Rd & S Helena St |
| 18779 | S Chambers Rd & Ohio Ave |
| 18786 | S Chambers Rd & Alameda Ave |
| 18787 | Chambers Rd & 1st Ave |
| 18788 | Chambers Rd & 6th Ave |
| 18789 | Chambers Rd & 8th Ave |
| 18790 | Chambers Rd & 10th Ave |
| 18791 | Chambers Rd & 13th Ave |
| 18792 | Colfax Ave & Chambers Rd |
| 18793 | Colfax Ave & Altura Blvd |
| 18794 | Sable Blvd & Colfax Ave |
| 18795 | Sable Blvd & 16th Pl |
| 18796 | Sable Blvd & Evergreen Ave |
| 18797 | Sable Blvd & Montview Blvd |
| 18798 | Sable Blvd & 23rd Ave |
| 18799 | Sable Blvd & 25th Ave |
| 18804 | Chambers Rd & 40th Ave |
| 18806 | 46th Ave & Chambers Rd |
| 18807 | 46th Ave & Fraser Way |
| 18808 | 46th Ave & Fairplay Way |
| 18809 | 46th Ave & Dearborn St |
| 18810 | 46th Ave & Andrews Dr |
| 18811 | Andrews Dr & 44th Ave |
| 18812 | 44th Ave & Denmark Ct |
| 18813 | Albrook Dr & Anaheim Ct |
| 18820 | Federal Blvd & W 17th Ave |
| 18821 | 35th Ave & Holly St |
| 18824 | Pinery PnR |
| 18836 | S Broadway & W Ridge Rd |
| 18837 | S Broadway & W Davies Ave |
| 18856 | S Broadway & S Lincoln Way |
| 18859 | Alameda Ave & S Lansing St |
| 18860 | Alameda Ave & S Dayton St |
| 18861 | 1st Ave & Fillmore Plaza |
| 18863 | W Colfax Ave & Mariposa St |
| 18865 | Leetsdale Dr & S Forest St |
| 18866 | Leetsdale Dr & S Forest St |
| 18867 | 104th Ave & Irma Dr |
| 18871 | Colorado Blvd & 106th Ave |
| 18872 | Colorado Blvd & 108th Ave |
| 18874 | Colorado Blvd & 112th Ave |
| 18875 | Colorado Blvd & 115th Ave |
| 18876 | Colorado Blvd & Woodglen Blvd |
| 18877 | Colorado Blvd & 119th Pl |
| 18881 | Colorado Blvd & 128th Ave |
| 18882 | Colorado Blvd & Cottonwood Lakes Blvd |
| 18887 | Colorado Blvd & Cottonwood Lakes Blvd |
| 18894 | Hwy 40 & Hwy 26 |
| 18895 | Paradise Hills PnR |
| 18896 | Genesee PnR |
| 18898 | Bergen Park PnR |
| 18906 | US 40 & Hwy 26 |
| 18920 | S Reservoir Rd & Mansfield Ave |
| 18923 | Francis St & 9th Ave |
| 18928 | Colorado Blvd & 120th Ave |
| 18929 | Colorado Blvd & 119th Pl |
| 18930 | Colorado Blvd & Woodglen Blvd |
| 18931 | Colorado Blvd & 115th Ave |
| 18932 | Colorado Blvd & 112th Ave |
| 18934 | Colorado Blvd & 108th Ave |
| 18935 | Colorado Blvd & 106th Ave |
| 18948 | S Buckley Rd & Hampden Ave |
| 18949 | S Buckley Rd & Floyd Ave |
| 18950 | S Buckley Rd & Dartmouth Ave |
| 18951 | S Buckley Rd & Bates Ave |
| 18952 | Yale Ave & S Buckley Rd |
| 18953 | Yale Ave & S Norfolk St |
| 18954 | Yale Ave & S Laredo St |
| 18955 | Olympic PnR |
| 18956 | S Chambers Rd & Bates Ave |
| 18957 | S Chambers Rd & Dartmouth Ave |
| 18958 | S Chambers Rd & Floyd Ave |
| 18960 | 9th Ave & Clermont St |
| 18976 | Parker PnR |
| 18977 | Downtown Boulder Station Gate 1 |
| 18982 | W Colfax Ave & Lipan St |
| 18992 | Colorado Blvd & 133rd Ave |
| 18994 | Conifer Rd & Durango St |
| 18999 | Grant St & 14th Ave |
| 19000 | Alameda Ave & Jamaica Way |
| 19003 | Bannock St & Speer Blvd |
| 19006 | Pecos St & W 64th Ave S |
| 19011 | W Kentucky Ave & S Tennyson St |
| 19012 | W Kentucky Ave & S Tennyson St |
| 19014 | S Monaco Pkwy & Cherry Crk Dr |
| 19015 | W Jewell Ave & S Allison St |
| 19017 | Chambers Rd & 12th Ave |
| 19018 | W Colfax Ave & Hawthorne Rd |
| 19021 | Denver West Pkwy & Denver West Blvd |
| 19026 | Canyon Blvd & 6th St |
| 19030 | 15th St & Little Raven St |
| 19031 | S Race St & Briarwood Ave |
| 19032 | S University Blvd & Dry Creek Rd |
| 19033 | S University Blvd & Kettle Ave |
| 19034 | S University Blvd & Mineral Ave |
| 19038 | S University Blvd & Otero Ave |
| 19039 | S University Blvd & University Way |
| 19040 | S University Blvd & Jamison Ave |
| 19041 | W Dartmouth Ave & S Platte River Dr |
| 19050 | W Dartmouth Ave & S Lipan St |
| 19051 | W Dartmouth Ave & S Tejon St |
| 19053 | 28th Ave & Madison St |
| 19054 | 29th Ave & Oneida St |
| 19055 | Pontiac St & 29th Ave |
| 19074 | Arapahoe at Village Center Station Gate A |
| 19099 | US 287 & Lucerne Dr |
| 19104 | Smoky Hill Rd & Radcliff Dr |
| 19105 | Hampden Ave & S Chambers Rd |
| 19106 | S Sable Blvd & Bayaud Ave |
| 19107 | S Sable Blvd & Bayaud Ave |
| 19109 | Arapahoe Rd & S Spruce St |
| 19111 | Arapahoe Rd & Greenwood Plaza Blvd |
| 19117 | 46th Ave & Durham Ct |
| 19119 | 3600 Block 40th Ave |
| 19121 | Sheridan Blvd & W 70th Ave |
| 19122 | Sheridan Blvd & W 70th Ave |
| 19126 | W 52nd Ave & Ingalls St |
| 19127 | Chambers Rd & 1st Ave |
| 19128 | Broadway & Glenarm Pl |
| 19143 | S Broadway & Dry Creek Rd |
| 19144 | S Broadway & W Dry Creek Rd |
| 19146 | Alameda Ave & S Airport Blvd |
| 19155 | S Kipling St & W Montgomery Ave |
| 19159 | US 85 & 144th Ave |
| 19160 | US 85 & 144th Ave |
| 19161 | US 85 & 120th Ave |
| 19162 | US 85 & 120th Ave |
| 19163 | US 85 & 104th Ave |
| 19164 | US 85 & 104th Ave |
| 19167 | 13200 Block Smith Rd |
| 19168 | 13200 Block Smith Rd |
| 19179 | S Broadway & Darley Ave |
| 19182 | S Broadway & Darley Ave |
| 19185 | Arapahoe Ave & Conestoga St |
| 19186 | Arapahoe Ave & Foothills Pkwy Farside |
| 19189 | Arapahoe Ave & Foothills Pkwy Nearside |
| 19193 | Broadway & Linden Ave |
| 19255 | S Kipling Pkwy & W Jewell Ave |
| 19256 | S Kipling Pkwy & W Dartmouth Ave |
| 19257 | S Kipling Pkwy & W Girton Dr |
| 19258 | S Kipling St & W Girton Dr |
| 19265 | Monaco St & 71st Ave |
| 19273 | 52nd Ave & Vasquez Blvd |
| 19276 | Dahlia St & 56th Ave |
| 19278 | 52nd Ave & Vasquez Blvd |
| 19279 | 72nd Ave & Elm St |
| 19281 | 72nd Ave & Monaco St |
| 19282 | 70th Ave & Newport St |
| 19283 | 47th Ave & Josephine St |
| 19285 | Quebec St & MLK Blvd |
| 19292 | Wadsworth Pkwy & Independence Dr |
| 19293 | Wadsworth Pkwy & Independence St |
| 19294 | Colfax Ave & Glencoe St |
| 19297 | W Jewell Ave & W Iliff Dr |
| 19298 | W Jewell Ave & S Harlan Cir |
| 19301 | W 52nd Ave & Ingalls St |
| 19302 | 52nd Ave & Adams St |
| 19304 | S Quebec St & Yale Ave |
| 19305 | Yale Ave & S Quebec St |
| 19308 | Broadway & Tamarac Ave |
| 19310 | Table Mesa Dr & Ithaca Dr |
| 19311 | Table Mesa Dr & Yale Rd |
| 19312 | 19th St & Iris Ave |
| 19313 | Table Mesa Dr & Stanford Ave |
| 19314 | Table Mesa Dr & Gillaspie Dr |
| 19315 | Table Mesa Dr & Yale Rd |
| 19327 | Jay Rd & Spine Rd |
| 19331 | Jay Rd & Spine Rd |
| 19332 | 28th St & Valmont Rd |
| 19334 | Crescent Dr & Baseline Rd |
| 19336 | S Broadway & Grinnell Dr |
| 19339 | Laurel Ave & McIntire St |
| 19342 | 6400 Block Arapahoe Rd |
| 19343 | Arapahoe Ave & 63rd St |
| 19359 | W 32nd Ave & Eliot St |
| 19364 | Denver West Pkwy & Denver West Cir |
| 19365 | 14100 Block Denver West Pkwy |
| 19366 | Denver West Pkwy & W 20th Ave |
| 19367 | W 20th Ave & Beech Ct |
| 19369 | W 20th Ave & Youngfield St |
| 19371 | W 20th Ave & Beech Ct |
| 19372 | Denver West Pkwy & W 20th Ave |
| 19373 | Denver West Pkwy & Denver West Cir |
| 19374 | 14100 Block Denver West Pkwy |
| 19375 | Louisiana Ave & S Broadway |
| 19376 | Louisiana Ave & S Grant St |
| 19385 | Broadway & Forest Ave |
| 19386 | Arapahoe Ave & Folsom St |
| 19387 | Arapahoe Ave & Conestoga St |
| 19390 | Gillaspie Dr & Darley Ave |
| 19395 | 28th St & CO 119 |
| 19406 | Sable Blvd & 13th Ave |
| 19410 | 21st Ave & Lincoln St |
| 19412 | W 88th Ave & Garrison St |
| 19414 | W 88th Ave & Independence St |
| 19415 | 21st Ave & Lincoln St |
| 19416 | W 88th Ave & Independence St |
| 19417 | Kipling St & Independence Way |
| 19418 | Kipling St & W 82nd Ave |
| 19419 | Kipling St & W 81st Ave |
| 19420 | Kipling St & W 80th Ave |
| 19421 | Kipling St & W 81st Ave |
| 19422 | Kipling St & W 82nd Ave |
| 19423 | Kipling St & Independence Way |
| 19439 | 21st Ave & Frontier St |
| 19441 | Lefthand Cir S & S Sunset St |
| 19447 | W 112th Ave & Alcott St |
| 19450 | South Boulder Rd & Centennial Dr W |
| 19451 | South Boulder Rd & McCaslin Blvd |
| 19452 | South Boulder Rd & Manhattan Dr |
| 19453 | South Boulder Rd & 76th St |
| 19454 | South Boulder Rd & Manhattan Dr |
| 19455 | South Boulder Rd & 76th St |
| 19456 | South Boulder Rd & McCaslin Blvd |
| 19459 | W 112th Ave & Legacy Ridge Pkwy |
| 19467 | Washington St & 6th St |
| 19471 | Washington Ave & 6th St |
| 19484 | Hwy 74 & Lewis Ridge Rd |
| 19485 | Hwy 74 & Lewis Ridge Rd |
| 19486 | S Quebec St & Mississippi Ave |
| 19487 | S Quebec St & Arkansas Ave |
| 19488 | Florida Ave & S Quebec St |
| 19489 | S Quebec Way & Florida Ave |
| 19490 | S Quebec Way & Iowa Ave |
| 19491 | S Quebec Way & Colorado Ave |
| 19492 | 1900 Block S Quebec Way |
| 19493 | S Yosemite St & Warren Ave |
| 19494 | S Yosemite St & Warren Ave |
| 19495 | 1900 Block S Quebec Way |
| 19496 | S Quebec Way & Colorado Ave |
| 19497 | S Quebec Way & Iowa Ave |
| 19498 | Florida Ave & S Quebec Way |
| 19499 | S Quebec St & Florida Ave |
| 19500 | S Quebec St & Arkansas Ave |
| 19503 | Leetsdale Dr & S Oneida St |
| 19504 | Leetsdale Dr & S Oneida St |
| 19506 | 1st Ave & Garfield St |
| 19551 | W 112th Ave & Benton St |
| 19552 | W 112th Ave & Eaton St |
| 19553 | W 112th Ave & Harlan St |
| 19554 | W 112th Ave & Kendall St |
| 19555 | W 112th Ave & Newland St |
| 19556 | Main St & W 113th Pl |
| 19557 | Main St & W 116th Ave |
| 19558 | Main St & W 117th Ave |
| 19560 | Main St & W 117th Ave |
| 19561 | Main St & W 116th Ave |
| 19563 | W 112th Ave & Newland St |
| 19564 | W 112th Ave & Kendall St |
| 19565 | W 112th Ave & Harlan St |
| 19566 | W 112th Ave & Eaton St |
| 19575 | 120th Ave & Steele St |
| 19576 | 120th Ave & Madison St |
| 19577 | 120th Ave & Colorado Blvd |
| 19578 | 120th Ave & Madison St |
| 19609 | S Chambers Rd & Yale Ave |
| 19610 | S Chambers Rd & Hampden Ave |
| 19611 | 3800 Block S Chambers Rd |
| 19612 | S Chambers Rd & Hampden Cir |
| 19613 | S Chambers Rd & Nassau Ave |
| 19614 | S Chambers Rd & Oxford Ave |
| 19615 | S Chambers Rd & Quincy Ave |
| 19618 | S Buckley Rd & Smoky Hill Rd |
| 19619 | S Buckley Rd & Wagontrail Pkwy |
| 19620 | S Buckley Rd & Stanford Ave |
| 19621 | Quincy Ave & S Buckley Rd |
| 19624 | S Chambers Rd & Oxford Ave |
| 19625 | S Chambers Rd & Nassau Ave |
| 19626 | 3800 Block S Chambers Rd |
| 19628 | S Chambers Rd & Bates Ave |
| 19629 | S Chambers Rd & Yale Ave S |
| 19660 | Flanders Way & 46th Ave |
| 19661 | 45th Ave & Ensenada St |
| 19662 | 45th Ave & Ceylon St |
| 19663 | 45th Ave & Biscay St |
| 19667 | Tower Rd & 45th Ave |
| 19687 | Spine Rd & Williams Fork Trail |
| 19688 | Spine Rd & 63rd St |
| 19689 | 63rd St & Longbow Dr |
| 19690 | 63rd St & Gunbarrel Ave |
| 19691 | 63rd St & Notting Hill Gate |
| 19692 | 30th St & Iris |
| 19694 | Baseline Rd & Manhattan Dr |
| 19696 | 55th St & Baseline Rd |
| 19723 | Greenbriar Blvd & Smuggler Way |
| 19724 | Lehigh St & Redstone Rd |
| 19725 | Lehigh St & Tin Cup Cir |
| 19726 | Lehigh St & Julliard St |
| 19727 | Lehigh St & Heidelberg Dr |
| 19728 | Huron St & W 116th Ave |
| 19729 | Huron St & W 116th Ave |
| 19734 | Longs Peak Ave & Gay St |
| 19735 | Longs Peak Ave & Grant St |
| 19763 | CO 119 & Village at The Peaks Mall |
| 19774 | Arapahoe Rd & S Parker Rd |
| 19776 | Walnut St & 16th St |
| 19777 | Walnut St & 18th St |
| 19797 | Greenbriar Blvd & Silver Plume Ln |
| 19799 | Lehigh St & Yarrow Ct |
| 19807 | 63rd St & Jay Rd |
| 19808 | 63rd St & Twin Lakes Rd |
| 19809 | 63rd St & Nautilus Dr |
| 19810 | 63rd St & Longbow Dr |
| 19815 | 28th St & Glenwood Dr |
| 19816 | 55th St & Tenino Ave |
| 19817 | Tenino Ave & Manhattan Dr |
| 19818 | Manhattan Dr & Manhattan Pl |
| 19819 | Baseline Rd & Crescent Dr |
| 19821 | Smoky Hill Rd & S Kalispell St |
| 19822 | Smoky Hill Rd & S Laredo St |
| 19824 | Smoky Hill Rd & Pheasant Run Pkwy |
| 19825 | Downtown Boulder Station Gate J |
| 19828 | CO 119 & 34th St |
| 19829 | 28th St & Glenwood Dr |
| 19831 | W Ellsworth Ave & Galapago St |
| 19832 | Galapago St & W 5th Ave |
| 19834 | W Kentucky Ave & S Yates St |
| 19836 | S Monaco Pkwy & Exposition Ave |
| 19838 | S Wadsworth Blvd & W Crestline Ave |
| 19839 | S Wadsworth Blvd & W Crestline Ave |
| 19842 | Florida Ave & S Syracuse St |
| 19844 | S Peoria St & Warren Pl |
| 19845 | S Peoria St & Warren Pl |
| 19848 | 88th Ave & Pearl St |
| 19855 | S Holly St & Cherry Crk S Dr |
| 19861 | 9000 Block Harlan St |
| 19865 | W Church Ave & S Nevada St |
| 19866 | S Federal Blvd & W Kenyon Ave |
| 19868 | MLK Blvd & Pontiac St |
| 19877 | S Parker Rd & Iliff Ave |
| 19878 | S Parker Rd & Yale Ave |
| 19879 | S Parker Rd & Bethany Dr |
| 19881 | W 112th Ave & Alcott St |
| 19884 | 2900 Block CO 119 |
| 19885 | 55th St & Central Ave |
| 19888 | S Hover St & Boston Ave |
| 19894 | S Hover St & Boston Ave |
| 19897 | MLK Blvd & Holly St |
| 19898 | CO 119 & Village at The Peaks Mall |
| 19904 | S Parker Rd & S Ulster St |
| 19909 | S Parker Rd & S Macon St |
| 19910 | S Parker Rd & S Lansing Way |
| 19911 | S Parker Rd & S Havana St |
| 19912 | S Parker Rd & Iliff Ave |
| 19916 | S Parker Rd & Florida Ave |
| 19917 | S Parker Rd & S Ulster St |
| 19918 | S Parker Rd & Mississippi Ave Nearside |
| 19920 | Leetsdale Dr & S Monaco Pkwy |
| 19921 | Leetsdale Dr & S Monaco Pkwy |
| 19923 | 30th St & Corona Trail |
| 19958 | Public Rd & South Boulder Rd |
| 19959 | US 287 & Diamond Cir |
| 19960 | US 287 & Goose Haven Dr |
| 19961 | US 287 & Diamond Cir |
| 19962 | US 287 & Jasper Rd |
| 19963 | W Baseline Rd & N Carr Ave |
| 19964 | W Baseline Rd & N Cornelius St |
| 19971 | US 287 & Lucerne Dr |
| 19973 | CO 119 & Airport Rd |
| 19979 | Canyon Blvd & 17th St |
| 19984 | S Federal Blvd & W Progress Ave |
| 19999 | S Sunset St & Lefthand Cir |
| 20001 | 52nd Ave & Monroe St |
| 20002 | 52nd Ave & Monroe St |
| 20003 | 6th Ave & Del Mar Cir W |
| 20005 | South Boulder Rd & Hwy 42 |
| 20006 | South Boulder Rd & Edessa Dr |
| 20007 | South Boulder Rd & Centaur Village Dr |
| 20008 | South Boulder Rd & Minotaur Dr |
| 20009 | South Boulder Rd & Coal Creek Dr |
| 20010 | Merlin Dr & E Spaulding St |
| 20012 | E Spaulding St & S Public Rd |
| 20013 | Merlin Dr & E Spaulding St |
| 20014 | South Boulder Rd & Coal Creek Dr |
| 20015 | South Boulder Rd & Minotaur Dr |
| 20016 | South Boulder Rd & Centaur Village Dr |
| 20030 | Bridge St & S 4th Ave |
| 20031 | Bridge St & S 8th Ave |
| 20032 | Bridge St & S 9th Ave |
| 20033 | Bridge St & Sheraton Ave |
| 20034 | Bridge St & S 18th Ave |
| 20035 | Bridge St & S 22nd Ave |
| 20037 | Bridge St & S 22nd Ave |
| 20038 | Bridge St & N 19th Ave |
| 20039 | Bridge St & N 13th Ave |
| 20041 | Bridge St & N 8th Ave |
| 20052 | 72nd Ave & Colorado Blvd |
| 20055 | S Chambers Rd & Yale Ave |
| 20056 | S Chambers Rd & Yale Ave |
| 20057 | S Parker Rd & Cottonwood Dr |
| 20058 | S Parker Rd & Cottonwood Dr |
| 20059 | Arapahoe Rd & S Dayton St |
| 20060 | Arapahoe Rd & S Dayton St |
| 20067 | 20th St & Pearl St |
| 20068 | Manhattan Dr & Santa Clara Pl |
| 20069 | Eisenhower Dr & Harrison Ave |
| 20078 | Lehigh St & Lafayette Dr |
| 20082 | W 72nd Ave & Bradburn Blvd |
| 20092 | W Dartmouth Pl & S Kipling Pkwy |
| 20093 | Englewood Pkwy & S Acoma St |
| 20094 | Englewood Pkwy & S Acoma St |
| 20095 | Leetsdale Dr & Exposition Ave |
| 20104 | Eppinger Blvd & Race St |
| 20124 | W 9th Ave & Mariposa St |
| 20125 | W 9th Ave & Kalamath St |
| 20127 | Speer Blvd & Washington St |
| 20128 | Speer Blvd & Washington St |
| 20130 | W 14th Ave & Julian St |
| 20132 | Federal Blvd & W 107th Pl |
| 20145 | Huron St & Kennedy Dr |
| 20171 | S Elati St & Englewood Pkwy |
| 20173 | Hampden Ave & S Sherman St |
| 20223 | Chambers Rd & 5th Ave |
| 20224 | Chambers Rd & 5th Ave |
| 20226 | S Uravan St & Tennessee Ave |
| 20227 | Kentucky Ave & S Uravan St |
| 20228 | Kentucky Ave & S Uravan St |
| 20229 | S Uravan St & Mississippi Ave |
| 20231 | Hampden Ave & Hampden Cir E |
| 20238 | S Uravan St & Mississippi Ave |
| 20239 | S Buckley Rd & Mexico Ave |
| 20240 | S Buckley Rd & Asbury Ave |
| 20247 | S Buckley Rd & Iliff Ave |
| 20248 | S Buckley Rd & Evans Ave |
| 20249 | S Buckley Rd & Asbury Ave |
| 20263 | Lamar St & W 62nd Ave |
| 20264 | Lamar St & W 61st Ave |
| 20265 | Lamar St & W 60th Ave |
| 20268 | Lamar St & W 60th Ave |
| 20269 | Lamar St & W 61st Ave |
| 20270 | Lamar St & W 62nd Ave |
| 20303 | Lamar St & W 64th Ave |
| 20306 | CO 119 & Four Mile Canyon Rd |
| 20309 | Evans Ave & S Quebec St |
| 20312 | W Kenyon Ave & S Inca St |
| 20313 | W Kenyon Ave & S Jason St |
| 20314 | S Kalamath St & W Lehigh Ave |
| 20315 | S Kalamath St & W Nassau Ave |
| 20329 | Girard Ave & S Dayton St |
| 20331 | Girard Ave & S Clinton Ct |
| 20332 | Girard Ave & S Boston Ct |
| 20336 | Hwy 74 & Pine Crest Dr |
| 20338 | Hwy 74 & Brookline Rd |
| 20339 | Hwy 74 & Stagecoach Blvd |
| 20349 | Hwy 74 & Stagecoach Blvd |
| 20350 | Hwy 74 & Brookline Rd |
| 20351 | Hwy 74 & Kerr Gulch Rd |
| 20352 | Genesee PnR |
| 20359 | Arapahoe Rd & Willow Creek Dr |
| 20364 | Arapahoe Rd & Valtec Ln |
| 20365 | Arapahoe Rd & Willow Creek Dr |
| 20368 | S Parker Rd & Lehigh Ave |
| 20370 | W Baseline Rd & N Cornelius St |
| 20372 | Kipling St & W 39th Ave |
| 20373 | Kipling St & W 39th Ave |
| 20376 | 1st Ave & Downing St |
| 20378 | S Broadway & County Line Rd |
| 20387 | Lamar St & W 58th Ave |
| 20388 | Lamar St & W 58th Ave |
| 20391 | Maxwell Pl & Fairplay St |
| 20394 | Leetsdale Dr & Exposition Ave |
| 20402 | Valmont Rd & 47th St |
| 20403 | Valmont Rd & 47th St |
| 20419 | Victorian Dr & Mainstreet |
| 20421 | Victorian Dr & Mainstreet |
| 20424 | W Alamo Ave & S Prince St Gate G |
| 20442 | Iliff Ave & S Trenton Way |
| 20443 | Iliff Ave & S Rosemary St |
| 20444 | 7800 Block Iliff Ave |
| 20446 | S Broadway & W Mineral Ave |
| 20453 | S Vance St & W Virginia Ave |
| 20454 | S Vance St & W Virginia Ave |
| 20455 | S Vance St & W Ohio Ave |
| 20456 | W Ohio Ave & S Vance St |
| 20463 | Arapahoe Rd & S Revere Pkwy |
| 20464 | Arizona Ave & S Cherry St |
| 20465 | S Birch St & Arizona Ave |
| 20466 | S Birch St & Louisiana Ave |
| 20467 | S Birch St & Arkansas Ave |
| 20468 | S Birch St & Florida Ave |
| 20469 | S Birch St & Iowa Ave |
| 20470 | S Birch St & Mexico Ave |
| 20471 | S Birch St & Mexico Ave |
| 20472 | S Birch St & Iowa Ave |
| 20473 | S Birch St & Florida Ave |
| 20474 | S Birch St & Arkansas Ave |
| 20475 | S Birch St & Louisiana Ave |
| 20481 | Arizona Ave & S Birch St |
| 20482 | Arizona Ave & S Cherry St |
| 20508 | W 8th Ave & Bryant St |
| 20515 | Pecos St & W 85th Ave |
| 20516 | Pecos St & W 85th Ave |
| 20522 | Larimer St & 21st St |
| 20523 | Simms St & W 6th Ave North Frontage Rd |
| 20525 | W 8th Ave & Mariposa St |
| 20528 | Girard Ave & S Galena St |
| 20529 | Girard Ave & S Florence St |
| 20530 | Girard Ave & S Dayton St |
| 20532 | Girard Ave & S Galena St |
| 20533 | Girard Ave & S Florence St |
| 20536 | US 287 & Miramonte Blvd |
| 20537 | US 287 & Miramonte Blvd |
| 20538 | S Ulster St & Tufts Ave (Nb |
| 20541 | Aspen Park PnR |
| 20547 | Downing St & Bruce Randolph Ave |
| 20552 | Downing St & 20th Ave |
| 20554 | Downing St & 26th Ave |
| 20555 | Downing St & 24th Ave |
| 20556 | Downing St & 24th Ave |
| 20559 | W 112th Ave & East Dr |
| 20564 | W 112th Ave & East Dr |
| 20569 | W 112th Ave & Pecos St |
| 20570 | Girard Ave & S Havana St |
| 20579 | W 7th Ave & Inca St |
| 20580 | W 7th Ave & Galapago St |
| 20593 | 72nd Ave & Brighton Blvd |
| 20637 | S Broadway & W Fair Ave |
| 20641 | W 46th Ave & Navajo St |
| 20642 | W 46th Ave & Navajo St |
| 20643 | Yale Ave & S Chambers Rd |
| 20644 | 46th Ave & Eugene Way |
| 20645 | 46th Ave & Enid Ct |
| 20659 | S Quebec St & Corp Center Pkwy |
| 20677 | W 26th Ave & Lowell Blvd |
| 20695 | S Buckley Rd & Ohio Pl Farside |
| 20696 | South Boulder Rd & Via Capri |
| 20712 | Speer Blvd & Downing St |
| 20715 | W 32nd Ave & Irving St |
| 20716 | W 32nd Ave & Irving St |
| 20717 | South Boulder Rd & S 55th St |
| 20718 | Potomac St & 6th Ave |
| 20728 | Girard Ave & S Lincoln St |
| 20745 | 17th St & Market St |
| 20754 | Pecos St & W 88th Ave |
| 20755 | W 88th Ave & Osage St |
| 20759 | Eppinger Blvd & Grant St |
| 20760 | 88th Ave & Washington St |
| 20761 | W 88th Ave & Fox Dr |
| 20762 | W 88th Ave & Huron St |
| 20763 | W 88th Ave & Lipan St |
| 20764 | Harlan St & W 92nd Ave |
| 20769 | W 88th Ave & Mariposa St |
| 20770 | W 88th Ave & Fox Dr |
| 20771 | W 88th Ave & Santa Fe Dr |
| 20772 | W 88th Ave & Huron St |
| 20776 | Knox Ct & W 1st Ave |
| 20777 | Knox Ct & W 3rd Ave |
| 20779 | Knox Ct & W 5th Ave |
| 20780 | Knox Ct & W 3rd Ave |
| 20809 | Temple Dr & S Xenia St |
| 20810 | Temple Dr & S Wabash St |
| 20811 | Temple Dr & S Wabash St |
| 20812 | Temple Dr & S Xenia St |
| 20813 | S Tamarac Dr & Girard Ave |
| 20818 | W 52nd Ave & Marshall St |
| 20819 | W 52nd Ave & Quay St |
| 20820 | W 52nd Ave & Saulsbury Ct |
| 20821 | W 55th Ave & Vance St |
| 20823 | W 52nd Ave & Teller St |
| 20824 | W 52nd Ave & Quay St |
| 20825 | Lamar St & W 56th Ave |
| 20826 | Lamar St & W 56th Ave |
| 20827 | Ralston Rd & Wadsworth Blvd |
| 20829 | Original Thornton & 88th Station Gate B |
| 20844 | Colorado Blvd & 110th Pl |
| 20846 | 45th Ave & Andes Ct |
| 20847 | 45th Ave & Argonne St |
| 20848 | 45th Ave & Ceylon St |
| 20849 | 45th Ave & Ensenada St |
| 20850 | 47th Ave & Flanders Way |
| 20851 | Green Vally Ranch Blvd & Flanders Way |
| 20855 | 42nd Ave & Lisbon St |
| 20856 | Malaya St & 42nd Ave |
| 20857 | Malaya St & 45th Ave |
| 20858 | Malaya & Green Valley Ranch Blvd |
| 20859 | Malaya St & 45th Ave |
| 20860 | Malaya St & 42nd Ave |
| 20865 | Chambers Rd & 46th Ave |
| 20866 | Chambers Rd & Bolling Dr |
| 20867 | 5000 Block Chambers Rd |
| 20868 | Chambers Rd & 53rd Ave |
| 20869 | Chambers Rd & Maxwell Pl |
| 20870 | Chambers Rd & 53rd Ave |
| 20871 | Chambers Rd & Bolling Dr |
| 20872 | Chambers Rd & 46th Ave |
| 20873 | Maxwell Pl & Chambers Rd |
| 20874 | Chambers Rd & 51st Ave |
| 20875 | Yale Ave & Marina Dr |
| 20876 | S Dayton Way & Iliff Ave |
| 20877 | S Dayton Way & Harvard Ave |
| 20878 | S Dayton Way & Vassar Ave |
| 20879 | Yale Ave & S Elmira St |
| 20881 | Yale Ave & S Havana St |
| 20882 | Yale Ave & S Elmira St |
| 20883 | S Dayton Way & Vassar Ave |
| 20884 | S Dayton Way & Harvard Ave |
| 20885 | S Dayton Way & Iliff Ave |
| 20897 | 100th Ave & Clayton St |
| 20898 | 100th Ave & Detroit St |
| 20953 | S Wadsworth Blvd & W Hampden Ave |
| 20958 | 104th Ave & Washington St |
| 20980 | 104th Ave & Irma Dr |
| 20982 | 104th Ave & Washington St |
| 20983 | 104th Ave & Grant Dr |
| 20989 | W 112th Ave & Huron St |
| 20991 | W 112th Ave & Pecos St |
| 20996 | Knox Ct & W 5th Ave |
| 21000 | Jersey St & 10th Ave |
| 21009 | US 287 & Niwot Rd |
| 21010 | US 287 & Niwot Rd |
| 21013 | W 92nd Ave & Sheridan Blvd |
| 21017 | S Broadway & Euclid Ave |
| 21022 | CO 119 & 30th St |
| 21023 | CO 119 & 34th St |
| 21032 | Gillaspie Dr & Grinnell Ave |
| 21037 | 55th St & Flatiron Pkwy |
| 21040 | W Ohio Ave & S Wadsworth Blvd |
| 21043 | Buchtel Blvd & S Colorado Blvd |
| 21050 | Alameda Ave & S Blackhawk St |
| 21058 | S Depew St & W Jewell Ave |
| 21060 | W 20th Ave & Routt St |
| 21061 | Denver West Pkwy & Denver West Blvd |
| 21062 | Denver West Pkwy & Denver West Dr |
| 21063 | Clarkson St & 20th Ave |
| 21066 | Mississippi Ave & S Colorado Blvd Farside |
| 21068 | 6800 Block Broadway |
| 21069 | 6800 Block Broadway |
| 21070 | W Jewell Ave & S Upham St |
| 21071 | Iliff Ave & S Revere St |
| 21072 | Iliff Ave & S Revere St |
| 21077 | W 38th Ave & Fox St |
| 21079 | W 44th Ave & Van Gordon St |
| 21080 | Smith Rd & Poplar St |
| 21081 | W 58th Ave & Ward Rd |
| 21086 | W 52nd Ave & Tennyson St |
| 21103 | Table Mesa Dr & Tantra Dr |
| 21105 | Girard Ave & S Havana St |
| 21106 | Iliff Ave & S Dayton Way |
| 21107 | W 20th Ave & Lamar St |
| 21109 | Maxwell Pl & Fairplay St |
| 21113 | Hover St & Purdue Ct |
| 21116 | Hover St & 11th Ave |
| 21121 | S Monaco Pkwy & Alaska Dr |
| 21129 | 120th Ave & Race St |
| 21130 | 3800 Block W 112th Ave |
| 21133 | S Sable Blvd & Arkansas Dr |
| 21135 | South Boulder Rd & Ceres Dr |
| 21147 | W 92nd Ave & Yates St |
| 21155 | Kipling St & W 49th Ave |
| 21160 | W 84th Ave & Elati St |
| 21165 | Champa St & 21st St |
| 21166 | Champa St & 19th St |
| 21167 | Champa St & 18th St |
| 21180 | Airport Blvd & 2nd Ave |
| 21181 | Airport Blvd & 6th Ave Nearside |
| 21182 | Airport Blvd & 6th Ave |
| 21183 | Airport Blvd & 2nd Ave |
| 21208 | S Clay St & W Asbury Ave |
| 21209 | S Clay St & W Warren Ave |
| 21217 | Bridge St & S 13th Ave |
| 21218 | S Parker Rd & Mountain Man Dr |
| 21219 | S Parker Rd & Plaza Dr |
| 21222 | US 287 & W 5th Ave |
| 21224 | Washington St & 73rd Ave |
| 21228 | W 92nd Ave & Ingalls St |
| 21230 | W 92nd Ave & Pierce St |
| 21235 | W 92nd Ave & W 91st Ct |
| 21236 | W 92nd Ave & Ingalls St |
| 21238 | Florida Ave & S Parker Rd |
| 21239 | 8800 Block Florida Ave |
| 21240 | Florida Ave & S Alton St |
| 21241 | Florida Ave & S Dayton St |
| 21242 | S Dayton St & Mexico Ave |
| 21243 | S Dayton St & Jewell Ave |
| 21244 | S Dayton St & S Parker Rd |
| 21245 | S Dayton St & Jewell Ave |
| 21246 | S Dayton St & Mexico Ave |
| 21247 | Florida Ave & S Dayton St |
| 21248 | Florida Ave & S Alton St |
| 21249 | 8800 Block Florida Ave |
| 21266 | Green Valley Ranch Blvd & Himalaya Rd |
| 21273 | MLK Blvd & Poplar St |
| 21277 | Wadsworth Blvd & W 52nd Ave |
| 21278 | Irving St & W Colfax Ave |
| 21279 | Decatur / Federal Station Gate G |
| 21282 | Kipling St & W 51st Pl |
| 21286 | US 287 & Empire Rd |
| 21313 | S Chambers Rd & Quincy Ave |
| 21314 | MLK Blvd & Elm St |
| 21324 | Arapahoe Ave & 62nd St |
| 21326 | C-470 & University PnR Gate B |
| 21342 | Sable Blvd & Colfax Ave |
| 21343 | S University Blvd & Otero Ave |
| 21356 | Auraria Pkwy & 9th St |
| 21357 | Auraria Pkwy & 9th St |
| 21367 | Federal Blvd & W 39th Ave |
| 21368 | W 14th Ave & Irving St |
| 21374 | Market St & 14th St |
| 21375 | Blake St & 14th St |
| 21377 | York St & 40th Ave |
| 21385 | S Dayton St & S Parker Rd |
| 21386 | S Quebec Way & S Xenia Way |
| 21387 | S Quebec Way & S Xenia Way |
| 21389 | S Parker Rd & S Emporia St |
| 21399 | 72nd Ave & Elm St |
| 21400 | 72nd Ave & CO 2 |
| 21403 | Mississippi Ave & S Norfolk St |
| 21404 | Mississippi Ave & S Buckley Rd |
| 21405 | Mississippi Ave & S Buckley Rd |
| 21411 | MLK Blvd & Glencoe St |
| 21416 | CO 119 & Saint Anton |
| 21417 | CO 119 & Saint Anton |
| 21419 | Leetsdale Dr & S Holly St |
| 21420 | Leetsdale Dr & S Holly St |
| 21421 | Kentucky Ave & Ada Cir |
| 21423 | Arapahoe Rd & US 287 |
| 21428 | W 53rd Ave & Wadsworth Bypass |
| 21429 | W 52nd Ave & Vance St |
| 21437 | Holly St & Tichy Blvd |
| 21439 | 27th Way & Moorhead Ave |
| 21440 | MLK Blvd & Holly St |
| 21441 | W 8th Ave & Wyandot St |
| 21442 | W 92nd Ave and City Center Dr |
| 21448 | S Kalamath St & W Lehigh Ave |
| 21449 | Hwy 40 & Lookout Mountain Rd |
| 21454 | S Buckley Rd & S Nucla Way |
| 21457 | S Chambers Rd & Evanston Way |
| 21458 | S Chambers Rd & Evanston Way |
| 21463 | W 38th Ave & Wyandot St |
| 21465 | Mississippi Ave & S Willow St |
| 21466 | Louisiana Ave & S Gaylord St |
| 21467 | Louisiana / Pearl Station Gate B |
| 21472 | Broadway & W Center Ave |
| 21473 | 2000 Block Hwy 224 |
| 21491 | W Ken Caryl Ave & S Simms St |
| 21492 | W Ken Caryl Ave & S Alkire St |
| 21494 | W Ken Caryl Ave & Shaffer Pkwy |
| 21495 | W Ken Caryl Ave & S Alkire St |
| 21497 | Arapahoe Rd & S Havana St |
| 21498 | Arapahoe Rd & S Lima St |
| 21499 | Arapahoe Rd & S Peoria St |
| 21501 | Arapahoe Rd & S Jordan Rd |
| 21504 | Arapahoe Rd & S Peoria St |
| 21505 | Arapahoe Rd & S Lima St |
| 21506 | Arapahoe Rd & S Havana St |
| 21511 | 9th Ave & Ivanhoe St |
| 21520 | Colfax Ave & Jasper St |
| 21538 | Grant St & 104th Ave |
| 21540 | Grant St & 102nd Ave |
| 21541 | Grant St & 100th Ave |
| 21542 | Grant St & 98th Pl |
| 21543 | Grant St & Thornton Pkwy |
| 21545 | Grant St & Eppinger Blvd |
| 21546 | Grant St & Thornton Pkwy |
| 21547 | Grant St & 98th Ave |
| 21548 | Grant St & 100th Ave |
| 21549 | Grant St & 102nd Ave |
| 21551 | Eppinger Blvd & Washington St |
| 21582 | Smoky Hill Rd & S Waco St |
| 21583 | Smoky Hill Rd & S Tower Rd |
| 21584 | Smoky Hill Rd & S Danube St |
| 21587 | S Picadilly Rd & Berry Dr |
| 21588 | S Picadilly Rd & Berry Dr |
| 21591 | Smoky Hill Rd & Danube St |
| 21592 | Smoky Hill Rd & S Tower Rd |
| 21604 | S Boston St & Arapahoe Rd |
| 21637 | Via Appia & South Boulder Rd |
| 21638 | Via Appia & W Harper St |
| 21639 | Via Appia & Lafayette St |
| 21640 | Via Appia & Sagebrush Way |
| 21641 | Via Appia & Tyler Ave |
| 21642 | W Pine St & Via Appia |
| 21643 | W Pine St & S Polk Ave |
| 21644 | W Pine St & Tyler Ave |
| 21645 | W Pine St & Hoover Ave |
| 21646 | Pine St & Johnson Ave |
| 21647 | Pine St & Grant Ave |
| 21649 | South Boulder Rd & Cannon Cir |
| 21650 | Pine St & Jefferson Ave |
| 21651 | Pine St & Johnson Ave |
| 21652 | W Pine St & Hoover Ave |
| 21653 | W Pine St & Tyler Ave |
| 21654 | W Pine St & S Polk Ave |
| 21655 | W Pine St & Via Appia |
| 21656 | Via Appia & Tyler Ave |
| 21657 | Via Appia & Sagebrush Way |
| 21658 | Via Appia & Lafayette St |
| 21659 | Via Appia & W Harper St |
| 21663 | Arapahoe Rd & N 101st St |
| 21665 | Leetsdale Dr & S Cherry St |
| 21666 | Leetsdale Dr & S Cherry St |
| 21667 | Arapahoe Rd & Stonehenge Dr |
| 21669 | Arapahoe Rd & N 101st St |
| 21670 | Arapahoe Rd & US 287 |
| 21672 | South Boulder Rd & S 55th St |
| 21673 | South Boulder Rd & Ed's Way |
| 21675 | South Boulder Rd & Ed's Way |
| 21682 | W 52nd Ave & Benton St |
| 21684 | Arapahoe Rd & S Clinton St |
| 21685 | 30th St & Eagle Way |
| 21691 | 5700 Block S Lowell Blvd |
| 21692 | Wadsworth Blvd & W 61st Ave |
| 21695 | Wadsworth Blvd & W 61st Ave |
| 21697 | South Boulder Rd & Main St |
| 21698 | S Picadilly Rd & Dorado Ave |
| 21699 | W Colfax Ave & Eaton St |
| 21708 | South Boulder Rd & Cherryvale Rd |
| 21709 | South Boulder Rd & Cherryvale Rd |
| 21711 | S Yosemite St & S Yosemite Cir |
| 21713 | Sable Blvd & 6th Ave |
| 21719 | 100th Ave & York St |
| 21723 | York St & Thornton Pkwy |
| 21724 | Federal Blvd & W 96th Ave |
| 21725 | Federal Blvd & W 96th Ave |
| 21731 | MLK Blvd & Colorado Blvd |
| 21732 | W 44th Ave & Harlan St |
| 21735 | 120th Ave & Race St |
| 21737 | 30th Ave & Quari St |
| 21738 | S Peoria St & Harvard Ave |
| 21739 | Smith Rd & Smith Dr |
| 21746 | 120th Ave & Claude Ct |
| 21748 | W 10th Ave & Upham Ct |
| 21749 | Dahlia St & 56th Ave |
| 21754 | S Parker Rd & Lincoln Ave |
| 21755 | S Parker Rd & Pine Ln |
| 21757 | W 112th Ave & Raleigh St |
| 21772 | Arapahoe Rd & S High St |
| 21779 | Brighton Blvd & 31st St |
| 21781 | W Colfax Ave & Welch St |
| 21794 | Aspen Park PnR |
| 21795 | S Colorado Blvd & Cherry Creek N Dr |
| 21800 | W 20th Ave & Benton St |
| 21807 | CO 119 & Boulder Falls |
| 21808 | CO 119 & Stinky Gulch Rd |
| 21814 | Lincoln Ave & Stonegate Pkwy |
| 21815 | Lincoln Ave & Jordan Rd |
| 21816 | Lincoln - Jordan PnR |
| 21817 | Lincoln Ave & Stonegate Pkwy |
| 21828 | Kentucky Ave & S Buckley Rd |
| 21829 | Kentucky Ave & Ohio Cir |
| 21849 | S Steele St & Ellsworth Ave |
| 21855 | Mountain View Ave & Hover St |
| 21857 | South Boulder Rd & Dixon Ave |
| 21858 | South Boulder Rd & Waneka Pkwy |
| 21865 | Del Mar Cir & Oswego St |
| 21867 | S Yosemite St & S Yosemite Cir |
| 21868 | Mansfield Ave & Loyola Dr |
| 21871 | 19th Ave & Andes St |
| 21872 | Baseline Rd & Caria Dr |
| 21880 | 40th Ave & Colorado Blvd |
| 21883 | W Colfax Ave & Colorado Mills |
| 21885 | W Colfax Ave & Colorado Mills |
| 21893 | CO 119 & Niwot Rd PnR |
| 21897 | Canyon Blvd & 3rd St |
| 21899 | Nederland PnR |
| 21900 | Paradise Hills PnR |
| 21917 | CO 119 & East St |
| 21918 | CO 119 & Hurricane Hill Rd |
| 21919 | CO 119 & Boulder Falls |
| 21920 | CO 119 & Mile Post 35 |
| 21921 | CO 119 & Magnolia Dr |
| 21922 | CO 119 & Hurricane Hill Rd |
| 21936 | Original Thornton & 88th Station Gate A |
| 21938 | S Tucson Way & Briarwood Ave |
| 21939 | S Tucson Way & Fremont Pl |
| 21940 | Fremont Pl & S Potomac St |
| 21945 | Fremont Pl & S Potomac St |
| 21946 | S Tucson Way & Fremont Pl |
| 21947 | S Tucson Way & Briarwood Ave |
| 21974 | Wadsworth Blvd & Marilyn Jean Dr |
| 21976 | Navajo St & W 33rd Ave |
| 21980 | Navajo St & W 37th Ave |
| 21985 | Pecos St & W 64th Ave N |
| 21994 | Thornton PnR Gate B |
| 21996 | Pecos St & W 88th Ave |
| 22002 | Huron St & Naiad Dr |
| 22003 | Broadway & Lee Hill Dr |
| 22004 | Broadway & Lee Hill Dr |
| 22009 | Sable Blvd & 6th Ave |
| 22014 | Zuni St & W 29th Ave |
| 22017 | 31st St & Ringsby Ct |
| 22019 | Federal Blvd & W 86th Ave |
| 22020 | Federal Blvd & W 86th Ave |
| 22029 | W 8th Ave & Simms St |
| 22030 | CO 119 & Mile Post 36 |
| 22033 | W 38th Ave & Lipan St |
| 22035 | 72nd Ave & Kearney St |
| 22036 | S Picadilly Rd & Dorado Ave |
| 22037 | S Boston St & Caley Ave |
| 22038 | Caley Ave & S Boston St |
| 22041 | Washington St & 49th Ave |
| 22045 | S Parker Rd & Pine Ln |
| 22046 | 70th Ave & Broadway |
| 22047 | Briarwood Ave & S Revere Pkwy |
| 22048 | Briarwood Ave & S Revere Pkwy |
| 22056 | S Broadway & W Rafferty Gardens Ave |
| 22058 | E Spaulding St & Dove Cove |
| 22077 | Yale Ave & S Colorado Blvd |
| 22078 | Smith Rd & Poplar St |
| 22079 | S University Blvd & County Line Rd |
| 22080 | S University Blvd & County Line Rd |
| 22084 | Western Ave & 55th St |
| 22085 | Conestoga St & Arapahoe Ave |
| 22086 | 55th St & Arapahoe Ave |
| 22087 | Olive St & 49th Ave |
| 22088 | 56th Ave & Monaco St |
| 22089 | 56th Ave & Bowen Ct |
| 22090 | 56th Ave & Quebec St |
| 22091 | 56th Ave & Bowen Ct |
| 22102 | S Reservoir Rd & Rice Dr |
| 22109 | S Himalaya St & Chenango Dr |
| 22110 | S Reservoir Rd & Rice Dr |
| 22112 | Via Appia & Eldorado Ln |
| 22113 | Via Appia & Nighthawk Cir |
| 22122 | Via Appia & W Pine St |
| 22123 | Via Appia & W Pine St |
| 22124 | Via Appia & Eldorado Ln |
| 22126 | S Airport Blvd & Centretech Pkwy |
| 22127 | S Airport Blvd & Alameda Pl |
| 22128 | S Airport Blvd & Alameda Pl |
| 22129 | S Airport Blvd & Alameda Pkwy |
| 22130 | Pecos St & Samuel Dr |
| 22147 | Alameda Ave & S Monroe St |
| 22149 | W Cross Dr & W Bowles Ave |
| 22155 | Colorado Blvd & Muriel Dr |
| 22167 | 13000 Block Colorado Blvd |
| 22168 | 13000 Block Colorado Blvd |
| 22200 | S Buckley Rd & Quincy Ave |
| 22201 | S Buckley Rd & Stanford Ave |
| 22216 | S Reservoir Rd & Quincy Ave |
| 22217 | S Broadway & W Jamison Ave |
| 22218 | S Broadway & Jamison Ave |
| 22219 | W 1st Ave & Pierce St |
| 22227 | S Buckley Rd & Quincy Ave |
| 22228 | South Boulder Rd & Angevine Way |
| 22232 | Chambers Rd & 13th Ave |
| 22235 | Josephine St & 6th Ave |
| 22243 | 21st Ave & Spencer St |
| 22244 | 21st Ave & Hackberry Cir |
| 22247 | Broadway & Yarmouth Ave |
| 22250 | Brighton Blvd & 29th St |
| 22252 | S Santa Fe Dr & W County Line Rd |
| 22253 | S Parker Rd & Valley Hi Dr |
| 22254 | S Parker Rd & Long Ave |
| 22255 | S Parker Rd & Broncos Pkwy |
| 22256 | S Parker Rd & Jamison Ave |
| 22257 | S Parker Rd & Long Ave |
| 22258 | S Parker Rd & Valley Hi Dr |
| 22259 | Grant St & Eppinger Blvd |
| 22264 | W Alameda Ave & S Perry St |
| 22268 | S Broadway & W Floyd Ave |
| 22288 | 5600 Block S Lowell Blvd |
| 22289 | Main St & Greenway Dr W |
| 22290 | Main St & W 119th Ave |
| 22291 | S Parker Rd & J Morgan Blvd |
| 22292 | S Parker Rd & J Morgan Blvd |
| 22298 | S University Blvd & Cherryridge Rd |
| 22299 | Peoria St & Del Mar Cir S |
| 22300 | 12th Ave & Harrison St |
| 22301 | South Boulder Rd & Robin Hood St |
| 22302 | South Boulder Rd & Robin Hood St |
| 22303 | Kipling St & W 18th Ave |
| 22307 | South Boulder Rd & Malory St |
| 22308 | South Boulder Rd & Saratoga Dr |
| 22314 | 5900 Block Broadway |
| 22318 | S Peoria St & Harvard Ave |
| 22323 | S Peoria St & Cornell Ave |
| 22325 | Bergen Park PnR |
| 22326 | US 40 & Lookout Mountain Rd |
| 22331 | S Monaco Pkwy & Nevada Pl |
| 22337 | Del Mar Cir & Quari Ct |
| 22338 | Del Mar Cir & Quari St |
| 22343 | Sable Blvd & 28th Ave |
| 22344 | South Boulder Rd & Plaza Dr |
| 22345 | South Boulder Rd & Plaza Dr |
| 22348 | Community College of Aurora |
| 22349 | Community College of Aurora |
| 22399 | Federal Blvd & W 104th Ave Farside |
| 22427 | Arapahoe Rd & Valtec Ln |
| 22432 | Tenino Ave & 55th St |
| 22435 | S University Blvd & Easter Ave |
| 22436 | Smoky Hill Rd & S Himalaya St |
| 22437 | Smoky Hill Rd & Himalaya St |
| 22438 | S Pratt Pkwy & Elgin Ave |
| 22440 | S Chambers Rd & S Chambers Way |
| 22441 | Arapahoe Rd & Marshallville Ditch Rd |
| 22442 | Arapahoe Rd & Marshallville Ditch Rd |
| 22444 | S Sable Blvd & Exposition Ave |
| 22450 | 120th Ave & York St |
| 22452 | Del Mar Cir & 6th Pl |
| 22453 | S Broadway & S Grant Way |
| 22454 | Centennial Blvd & S Broadway |
| 22455 | S Broadway & S Grant Way |
| 22466 | W 50th Ave & Hooker St |
| 22470 | Hampden Ave & S University Blvd |
| 22480 | Hampden Ave & S Colorado Blvd |
| 22481 | Hampden Ave & S University Blvd |
| 22491 | S University Blvd & County Line Rd Farside |
| 22499 | Hover St & 3rd Ave |
| 22500 | Hover St & 21st Ave |
| 22502 | Hover St & Mountain View Ave |
| 22509 | 30th St & Marine St |
| 22517 | Hover St & 3rd Ave |
| 22518 | Hover St & Mountain View Ave |
| 22519 | Hover St & 15th Ave |
| 22520 | 21st Ave & Hover St |
| 22521 | 21st Ave & Frontier St |
| 22523 | 21st Ave & Vivian St |
| 22530 | S Wadsworth Blvd & W Stanford Ave |
| 22536 | 55th St & Flatiron Pkwy |
| 22545 | Arapahoe Rd & N 111th St |
| 22547 | Gay St & 21st Ave |
| 22548 | Gay St & 21st Ave |
| 22560 | 8th Ave & Sherman St |
| 22562 | 29th Ave & Franklin St |
| 22563 | 28th Ave & High St |
| 22564 | 29th Ave & Franklin St |
| 22566 | US 36 & Table Mesa Station Gate D |
| 22572 | 15th St & Wynkoop St |
| 22573 | 15th St & Delgany St |
| 22574 | 15th St & Wynkoop St |
| 22575 | 15th St & Platte St |
| 22577 | 15th St & Delgany St |
| 22583 | 15th St & Central St |
| 22589 | Eudora St & 58th Ave |
| 22594 | W 72nd Ave & Yates St |
| 22596 | Kipling St & W Colfax Ave |
| 22599 | Arapahoe Rd & S Galena St |
| 22600 | Arapahoe Rd & S Galena St |
| 22604 | S Havana St & S Parker Rd |
| 22631 | S Santa Fe Dr & W Mineral Ave |
| 22641 | 2nd Ave. & Abilene St. |
| 22645 | S Buckley Rd & Dartmouth Ave |
| 22647 | Arapahoe Rd & 65th St |
| 22653 | S Kipling St & W Yale Ave |
| 22654 | S Kipling St & W Yale Ave |
| 22660 | W 58th Ave & Carr St |
| 22668 | 8500 Block Alameda Ave |
| 22674 | Sheridan Blvd & W 8th Ave |
| 22675 | Dad Clark Dr & S University Blvd |
| 22676 | S University Blvd & Dad Clark Dr |
| 22678 | Williams St & 29th Ave |
| 22684 | Yale Ave & S Brook Dr |
| 22685 | Yale Ave & S Cherry St |
| 22686 | Mansfield Ave & S Pagosa St |
| 22700 | Curtis St & 18th St |
| 22701 | Curtis St & 20th St |
| 22707 | Sheridan Blvd & W Colfax Ave |
| 22711 | Spine Rd & Gunpark Dr |
| 22714 | 29th Ave & Lafayette St |
| 22715 | 120th Ave & Colorado Blvd |
| 22716 | 120th Ave & Birch Dr |
| 22717 | 120th Ave & Fairfax St |
| 22718 | 120th Ave & Holly St |
| 22730 | S 4th Ave & Bromley Ln |
| 22731 | S 4th Ave & Voiles St |
| 22732 | S 4th Ave & Jessup St |
| 22733 | S 4th Ave & Skeel St |
| 22736 | S 4th Ave & Skeel St |
| 22737 | S 4th Ave & Laurel St |
| 22738 | S 4th Ave & Voiles St |
| 22739 | S 4th St & Bromley Ln |
| 22752 | 120th Ave & Niagara St |
| 22753 | 120th Ave & Niagara St |
| 22754 | 120th Ave & Holly St |
| 22755 | 120th Ave & Fairfax St |
| 22756 | 120th Ave & Birch Dr |
| 22763 | W 53rd Ave & Wadsworth Bypass |
| 22765 | S Wadsworth Blvd & W Stanford Ave |
| 22773 | Federal Blvd & W 19th Ave |
| 22776 | Mansfield Ave & Loyola Dr |
| 22781 | McCaslin Blvd & Dillon Rd |
| 22807 | Baseline Rd & 55th St |
| 22809 | Baseline & Meadow Glen Dr |
| 22811 | Baseline & Meadow Glen Dr |
| 22812 | Baseline Rd & Cherryvale Rd |
| 22813 | Baseline Rd & Cherryvale Rd |
| 22814 | Cherryvale Rd & Dimmit Dr |
| 22817 | Baseline Rd & Stearns Ave |
| 22818 | Baseline Rd & Stearns Ave |
| 22819 | Baseline Rd & Lakeview Dr |
| 22820 | Baseline Rd & Lakeview Dr |
| 22821 | 6800 Block Baseline Rd |
| 22822 | 6800 Block Baseline Rd |
| 22823 | Baseline Rd & Mallard Pond Dr |
| 22824 | Baseline Rd & Mallard Pond Dr |
| 22825 | Baseline Rd & 75th St |
| 22826 | Baseline Rd & 75th St |
| 22827 | Baseline Rd & Wewoka Dr |
| 22828 | Baseline Rd & Wewoka Dr |
| 22829 | Baseline Rd & Ord Dr |
| 22830 | Baseline Rd & Ord Dr |
| 22831 | Baseline Rd & Nyland Way |
| 22832 | Baseline Rd & Nyland Way |
| 22833 | 8400 Block Baseline Rd |
| 22834 | 8400 Block Baseline Rd |
| 22835 | Baseline Rd & Elgin Dr |
| 22836 | Baseline Rd & Elgin Dr |
| 22837 | Baseline Rd & King St |
| 22838 | Baseline Rd & King St |
| 22839 | Baseline Rd & N 95th St |
| 22842 | Baseline Rd & Rendezvous Dr |
| 22843 | Baseline Rd & Indian Peaks Dr |
| 22845 | Baseline Rd & Aspen Ridge Dr |
| 22858 | Baseline Rd & Indian Peaks Dr |
| 22859 | Baseline Rd & Platt Middle School |
| 22860 | Baseline Rd & Platt Middle School |
| 22863 | Cherryvale Rd & Baseline Rd |
| 22864 | Josephine St & Steavenson Pl |
| 22875 | Alameda Ave & S Monaco Pkwy |
| 22876 | Greenbriar Blvd & Greenbriar Ct |
| 22880 | Baseline Rd & 55th St |
| 22884 | Mississippi Ave & S Racine Way |
| 22885 | Ken Pratt Blvd & S Sherman St |
| 22888 | Arapahoe Rd & Cross Creek Dr |
| 22892 | W 88th Ave & Osage St |
| 22894 | Hampden Ave & Hampden Pl |
| 22895 | Hampden Ave & Hampden Pl |
| 22904 | Lincoln Ave & 6th St |
| 22906 | 8700 Block Ridgeline Blvd |
| 22907 | 8900 Block Ridgeline Blvd |
| 22917 | Wadsworth Blvd & W 4th Ave |
| 22924 | Den Commercial Vehicle Holding Area |
| 22925 | S Reservoir Rd & S Gibraltar St |
| 22926 | S Reservoir Rd & S Gibraltar St |
| 22936 | CO 119 & Mile Post 36 |
| 22937 | 56th Ave & Logan St |
| 22938 | 56th Ave & Logan St |
| 22942 | Peoria St & Del Mar Cir S |
| 22943 | 88th Ave & Rainbow Ave |
| 22944 | 88th Ave & Devonshire Blvd |
| 22945 | 88th Ave & Welby Rd |
| 22947 | 88th Ave & Monroe St |
| 22948 | 88th Ave & Colorado Blvd |
| 22949 | 88th Ave & Dahlia St |
| 22952 | 88th Ave & 90th Ave |
| 22953 | Brighton Rd & 88th Ave |
| 22954 | 8600 Block Brighton Rd |
| 22955 | Brighton Rd & 82nd Ave |
| 22956 | 80th Ave & Hollywood St |
| 22957 | 80th Ave & Kimberly St |
| 22958 | 80th Ave & Larkwood St |
| 22965 | Monaco St & 80th Ave |
| 22966 | Monaco St & 78th Way |
| 22967 | Monaco St & 76th Ave |
| 22968 | 76th Ave & Leyden Ln |
| 22969 | Kearney St & 76th Ave |
| 22970 | Kearney St & 74th Pl |
| 22973 | Kearney St & 74th Pl |
| 22974 | 76th Ave & Krameria St |
| 22975 | 76th Ave & Leyden St |
| 22976 | Monaco St & 76th Pl |
| 22977 | Monaco St & 78th Way |
| 22978 | Monaco St & 80th Ave |
| 22979 | 80th Ave & Larkwood St |
| 22980 | 80th Ave & Kimberly St |
| 22981 | 80th Ave & Hollywood St |
| 22982 | Brighton Rd & 82nd Ave |
| 22983 | Brighton Rd & 84th Ave |
| 22984 | 8600 Block Brighton Rd |
| 22986 | 88th Ave & 89th Ave |
| 22988 | 88th Ave & Dahlia St |
| 22989 | 88th Ave & Colorado Blvd |
| 22990 | 88th Ave & Monroe St |
| 22993 | 88th Ave & Devonshire Blvd |
| 22994 | 88th Ave & York St |
| 22998 | Broadway & North St |
| 23004 | Arapahoe Rd & Yarrow St |
| 23005 | Arapahoe Rd & Yarrow St |
| 23006 | W Kenyon Ave & S Sheridan Blvd |
| 23007 | W Kenyon Ave & S Lowell Blvd |
| 23008 | W Kenyon Ave & S Lowell Blvd |
| 23009 | W Kenyon Ave & S Sheridan Blvd |
| 23012 | S Parker Rd & Indianpipe Ln |
| 23013 | S Parker Rd & Indianpipe Ln |
| 23014 | Peoria St & Albrook Dr |
| 23015 | 10300 Block Arapahoe Rd |
| 23027 | 6300 Block Broadway |
| 23028 | 10300 Block Arapahoe Rd |
| 23031 | 120th Ave & Jasmine St |
| 23032 | 120th Ave & Jasmine St |
| 23037 | Wadsworth Blvd & W 2nd Ave |
| 23041 | I-25 & Broadway Station |
| 23042 | Alameda Station |
| 23043 | 10th & Osage Station |
| 23044 | Colfax at Auraria Station |
| 23046 | 16th & California Station |
| 23047 | 18th & California Station |
| 23048 | 20th & Welton Station |
| 23049 | 25th & Welton Station |
| 23051 | 30th & Downing Station |
| 23053 | 25th & Welton Station |
| 23054 | 20th & Welton Station |
| 23055 | 18th & Stout Station |
| 23056 | 16th & Stout Station |
| 23058 | Colfax at Auraria Station |
| 23059 | 10th & Osage Station |
| 23060 | Alameda Station |
| 23061 | I-25 & Broadway Station Center Track |
| 23065 | Brighton Rd & 84th Ave |
| 23066 | Broadway & North St |
| 23068 | S Federal Blvd & W Girard Ave |
| 23069 | S Federal Blvd & W Girard Ave |
| 23074 | Downing St & 18th Ave |
| 23103 | Thornton PnR Gate A |
| 23131 | Vance St & W 92nd Ave |
| 23132 | 9100 Block Vance St |
| 23133 | Vance St & W 90th Ave |
| 23134 | W 90th Ave & Wadsworth Blvd |
| 23135 | Vance St & W 90th Ave |
| 23136 | 9100 Block Vance St |
| 23137 | Vance St & W 92nd Ave |
| 23147 | Eppinger Blvd & Gaylord St |
| 23161 | Virginia Ave & S Colorado Blvd |
| 23162 | Virginia Ave & S Birch St |
| 23163 | S Cherry St & Virginia Ave |
| 23181 | Grant St & 88th Ave |
| 23182 | 88th Ave & Grant St |
| 23183 | 88th Ave & Pearl St |
| 23184 | Eppinger Blvd & Clarkson St |
| 23185 | Eppinger Blvd & Ogden St |
| 23186 | Eppinger Blvd & Hoffman Way |
| 23187 | Gaylord St & Eppinger Blvd |
| 23188 | 100th Ave & Madison St |
| 23189 | Colorado Blvd & 100th Ave |
| 23191 | Colorado Blvd & 104th Ave |
| 23192 | Colorado Blvd & 100th Ave |
| 23193 | 100th Ave & Madison St |
| 23194 | Eppinger Blvd & Hoffman Way |
| 23195 | Eppinger Blvd & Ogden St |
| 23200 | S Boston St & Arapahoe Rd |
| 23205 | 30th & Downing Station |
| 23206 | Downing St & 30th St |
| 23207 | Alameda Ave & S Lincoln St |
| 23208 | Cedar Ave & S Lincoln St |
| 23209 | S Cherokee St & W Ellsworth Ave |
| 23210 | S Cherokee St & W Bayaud Ave |
| 23212 | S Cherokee St & W Bayaud Ave |
| 23213 | S Cherokee St & W Ellsworth Ave |
| 23215 | W Colfax Ave & 14th St |
| 23216 | W Colfax Ave & Elati St |
| 23217 | W Colfax Ave & Bannock St |
| 23218 | W 38th Ave & Fox St |
| 23219 | Park Ave West & Globeville Rd |
| 23221 | 22nd St & Larimer St |
| 23222 | Lawrence St & 20th St |
| 23223 | Park Ave West & Lawrence St |
| 23224 | Park Ave West & Blake St |
| 23225 | Park Ave West & Globeville Rd |
| 23226 | Jay Rd & Juhls Dr |
| 23232 | Brighton Rd & 81st Ave |
| 23233 | Brighton Rd & 81st Ave |
| 23234 | Monaco St & 77th Pl |
| 23235 | Monaco St & 77th Pl |
| 23249 | S Cherokee St & W Cedar Ave |
| 23250 | S Cherokee St & W Byers Pl |
| 23256 | Hover St & Dale Pl |
| 23257 | Hover St & Exner Pl |
| 23258 | Hover St & 9th Ave |
| 23259 | Hover St & 9th Ave |
| 23261 | Hover St & 20th St |
| 23262 | Hover St & 20th St |
| 23282 | Pratt St & 6th Ave |
| 23283 | Longs Peak Ave & Francis St |
| 23285 | Francis St & 8th Ave |
| 23287 | Francis St & 9th Ave |
| 23314 | Lashley St & E 9th Ave |
| 23315 | Lashley St & Chinook Pl |
| 23316 | Lashley St & Elk Pl |
| 23317 | Lashley St & Elk Pl |
| 23318 | Lashley St & E Mountain View Ave |
| 23319 | Lashley St & Caribou Pl |
| 23326 | 17th Ave & Collyer St |
| 23327 | 17th Ave & Lamplighter Dr |
| 23332 | Collyer St & 21st Ave |
| 23333 | Alpine St & Elliott St |
| 23334 | Alpine St & Elliott St |
| 23337 | Alpine St & Saint Clair Ave |
| 23338 | Alpine St & Saint Clair Ave |
| 23339 | Alpine St & E Longs Peak Ave |
| 23340 | Alpine St & E Longs Peak Ave |
| 23342 | Lefthand Cir & S Sunset St |
| 23350 | S Sunset St & Sunset Pl |
| 23351 | S Sunset St & Sunset Pl |
| 23359 | Terry St & 2nd Ave |
| 23360 | Terry St & 2nd Ave |
| 23364 | E 17th Ave & Lamplighter Dr |
| 23365 | E 17th Ave & Lashley St |
| 23377 | Kimbark St & Longs Peak Ave |
| 23378 | Francis St & Sharpe Pl |
| 23382 | 120th Ave & Pennsylvania St |
| 23383 | Huron St & W 106th Ave |
| 23387 | S Colorado Blvd & Virginia Ave |
| 23394 | 120th Ave & Pennsylvania St |
| 23397 | Osage St & 20th St |
| 23400 | 20th St & Chestnut St |
| 23401 | 20th St & Blake St |
| 23402 | 20th St & Chestnut St |
| 23405 | Osage St & 20th St |
| 23406 | South Boulder Rd & Etna Dr |
| 23407 | South Boulder Rd & Etna Ct |
| 23408 | Park Ave West & Clarkson St |
| 23410 | S Kipling St & W Bowles Ave |
| 23413 | W 20th Ave & Zinnia St |
| 23414 | W 20th Ave & Zang St |
| 23415 | 17th St & Canyon Blvd |
| 23416 | Alameda Ave & S Joplin St |
| 23417 | Alameda Ave & S Joplin St |
| 23420 | Havana St & 40th Ave |
| 23422 | Smith Rd & Havana St (Denver County Jail |
| 23423 | Colorado Department of Corrections |
| 23424 | Smith Rd & Havana St |
| 23425 | Havana St & 37th Ave |
| 23428 | Mississippi Ave & S Kenton Way |
| 23429 | Maxwell Pl & Sable St |
| 23437 | W 52nd Ave & Sheridan Blvd |
| 23440 | W Jewell Ave & S Kipling Pkwy |
| 23446 | Northglenn & 112th Station Gate B |
| 23448 | Smoky Hill Rd & Pheasant Run Pkw |
| 23449 | Smoky Hill Rd & S Laredo St |
| 23450 | Smoky Hill Rd & S Kalispell St |
| 23451 | S Chambers Rd & Layton Pl |
| 23452 | S Chambers Rd & Layton Pl |
| 23456 | S Chambers Rd & Smoky Hill Rd |
| 23457 | S Chambers Rd & S Fraser Cir |
| 23459 | National Renewable Energy Lab |
| 23463 | Washington St & Iowa St |
| 23464 | Washington Ave & Iowa St |
| 23465 | W 112th Ave & Benton St |
| 23466 | W 112th Ave & Wolff St |
| 23467 | W 112th Ave & Wolff St |
| 23468 | Denver West Pkwy & Denver West Dr |
| 23480 | 104th Ave & Colorado Blvd |
| 23486 | S Buckley Rd & Quincy Ave |
| 23488 | 15th St & Little Raven St |
| 23499 | 104th Ave & Colorado Blvd |
| 23505 | Lincoln Ave & S Havana St |
| 23506 | Lincoln Ave & S Havana St |
| 23507 | Sheridan Blvd & W 78th Ave |
| 23509 | S Federal Blvd & W Warren Ave |
| 23511 | Buchtel Blvd & S Monroe St |
| 23513 | 21st St & Champa St |
| 23516 | 56th Ave & Quebec St |
| 23518 | 33rd Ave & Oakland St |
| 23565 | Ward Rd & W 52nd Ave |
| 23569 | Yank Way & W 63rd Ave |
| 23587 | W Ken Caryl Ave & C-470 |
| 23588 | Valley Pkwy & Mountain Pine Dr |
| 23589 | Valley Pkwy & Club Dr |
| 23590 | Valley Pkwy & Buckthorn Dr S |
| 23591 | Valley Pkwy & Buckthorn Dr N |
| 23592 | Valley Pkwy & Mahonia Dr |
| 23593 | Valley Pkwy & Dawn Heath Dr |
| 23594 | Valley Pkwy & Long Spur Dr |
| 23595 | S Simms St & Meadows Dr |
| 23596 | S Simms St & W Fremont Ave |
| 23597 | S Simms St & W Coal Mine Ave |
| 23598 | S Simms St & W Bowles Ave |
| 23599 | S Simms St & W Brandt Pl |
| 23600 | S Simms St & W Arlington Ave |
| 23601 | S Simms St & W Hialeah Pl |
| 23602 | S Simms St & W Chenango Ave |
| 23603 | S Simms St & W Marlowe Ave |
| 23604 | W Quincy Ave & S Swadley Ct |
| 23605 | W Quincy Ave & S Union St |
| 23606 | W Quincy Ave & S Wright Way |
| 23607 | W Quincy Ave & S Youngfield St |
| 23608 | W Quincy Ave & S Arbutus Way |
| 23609 | W Quincy Ave & S Cole Ct |
| 23610 | W Quincy Ave & S Eldridge St |
| 23611 | W Quincy Ave & S Eldridge St |
| 23612 | W Quincy Ave & S Cole Ct |
| 23613 | W Quincy Ave & S Arbutus Way |
| 23614 | W Quincy Ave & S Youngfield St |
| 23615 | W Quincy Ave & S Wright Way |
| 23616 | W Quincy Ave & S Union St |
| 23617 | W Quincy Ave & S Swadley Ct |
| 23618 | S Simms St & W Marlowe Ave |
| 23619 | S Simms St & W Chenango Ave |
| 23620 | S Simms St & W Belleview Ave |
| 23621 | S Simms St & W Arlington Ave |
| 23622 | S Simms St & W Cross Ave |
| 23623 | S Simms St & W Bowles Ave |
| 23624 | S Simms St & W Coal Mine Ave |
| 23625 | S Simms St & W Fremont Ave |
| 23626 | S Simms St & Gore Range Rd |
| 23638 | York St & Thornton Pkwy |
| 23639 | York St & 97th Ave |
| 23640 | York St & 98th Ave |
| 23641 | 100th Ave & Steele St |
| 23642 | 100th Ave & Steele St |
| 23644 | York St & 98th Ave |
| 23645 | York St & 97th Ave |
| 23647 | Colorado Blvd & Muriel Dr |
| 23649 | Quincy Ave & S Jasper St |
| 23650 | Quincy Ave & S Jasper St |
| 23659 | S Buckley Rd & Wagontrail Pkwy |
| 23671 | W 112th Ave & Stratford Lakes Dr |
| 23672 | 3800 Block W 112th Ave |
| 23675 | Indiana St & S Golden Rd |
| 23676 | Indiana St & S Golden Rd |
| 23677 | S Chambers Rd & Belleview Ave |
| 23679 | Colorado Blvd & Arrowhead Pass Rd |
| 23680 | Colorado Blvd & Arrowhead Pass Rd |
| 23683 | 7100 Block S Boulder Rd |
| 23684 | South Boulder Rd & Clyncke Ln |
| 23686 | W 90th Ave & Wadsworth Blvd |
| 23697 | S Kipling St & W Hampden Ave |
| 23699 | Chambers Rd & Green Valley Ranch Blvd |
| 23700 | Northglenn & 112th Station Gate A |
| 23701 | Sheridan Blvd & W 66th Ave |
| 23702 | Sheridan Blvd & W 66th Ave |
| 23704 | Mississippi Ave & S Willow St |
| 23706 | Tower Rd & 47th Ave |
| 23707 | Tower Rd & 47th Ave |
| 23708 | 27th & Welton Station |
| 23709 | 27th & Welton Station |
| 23711 | S Buckley Rd & S Pagosa Way |
| 23712 | Colfax Ave & Dunkirk St |
| 23718 | 104th Ave & Steele St |
| 23719 | 104th Ave & Steele St |
| 23721 | CO 93 & Mile Post 11 |
| 23722 | CO 93 & Mile Post 11 |
| 23724 | Washington St & 76th Ave |
| 23727 | W Exposition Ave & S Zuni St |
| 23728 | W Exposition Ave & S Zuni St |
| 23773 | Virginia Ave & S Birch St |
| 23795 | W 13th Ave & Speer Blvd |
| 23796 | US 287 & Lookout Rd |
| 23797 | US 287 & Lookout Rd |
| 23798 | US 287 & Dawson Dr |
| 23799 | US 287 & Dawson Dr |
| 23809 | S Tower Rd & Iliff Ave |
| 23810 | S Tower Rd & Dickenson Pl |
| 23811 | S Tower Rd & S Telluride St |
| 23812 | Amherst Ave & S Tower Rd |
| 23813 | Amherst Ave & Bates Ave |
| 23814 | S Ceylon Way & Columbia Pl |
| 23815 | S Ceylon Way & Eldorado Pl |
| 23822 | Amherst Ave & Bates Ave |
| 23823 | Amherst Ave & S Argonne St |
| 23824 | S Tower Rd & S Telluride St |
| 23825 | S Tower Rd & Dickenson Pl |
| 23826 | S Tower Rd & Iliff Ave |
| 23835 | S Buckley Rd & Yale Ave |
| 23839 | S Quebec St & Business Center Dr |
| 23840 | S Quebec St & Palomino Pkwy |
| 23841 | S Quebec St & Palomino Park Ln |
| 23842 | S Quebec St & Ashburn Ln |
| 23843 | S Quebec St & Collegiate Dr |
| 23844 | S Quebec St & Trailhead Rd |
| 23846 | S Quebec St & Timberline Rd |
| 23847 | S Quebec St & Collegiate Dr |
| 23848 | S Quebec St & Mountain Brush Cir |
| 23849 | S Quebec St & Chestnut Hill St |
| 23851 | S Quebec St & Chestnut Hill St |
| 23879 | S Buckley Rd & Mexico Ave |
| 23880 | S Buckley Rd & Arkansas Pl |
| 23881 | S Buckley Rd & Arkansas Ave |
| 23882 | S Buckley Rd & Mississippi Ave |
| 23883 | S Buckley Rd & Kentucky Ave |
| 23886 | Airport Blvd & 6th Ave Farside |
| 23887 | Airport Blvd & 8th Ave |
| 23889 | Airport Blvd & 10th Ave |
| 23890 | Airport Blvd & 13th Ave |
| 23902 | Tower Rd & 32nd Pkwy |
| 23907 | Airport Blvd & 13th Ave |
| 23908 | Airport Blvd & 10th Ave |
| 23909 | Airport Blvd & 8th Ave |
| 23912 | S Buckley Rd & Kentucky Ave |
| 23913 | S Buckley Rd & Mississippi Ave |
| 23914 | S Buckley Rd & Arkansas Ave |
| 23915 | S Buckley Rd & Arkansas Dr |
| 23916 | S Buckley Rd & Iliff Ave |
| 23917 | S Buckley Rd & Yale Ave |
| 23918 | S Buckley Rd & Bates Ave |
| 23920 | S Buckley Rd & Floyd Ave |
| 23924 | Pearl St & 29th St |
| 23925 | Pearl St & 29th St |
| 23927 | W 63rd Ave & Wright St |
| 23928 | S Cherry St & Tennessee Ave |
| 23932 | Old Wadsworth Bl & W 53rd Ave |
| 23933 | Old Wadsworth Blvd & W 53rd Ave |
| 23955 | Park Ave West & Wewatta St |
| 23956 | Park Ave W & Delgany St |
| 23981 | Florida Ave & S Beeler St |
| 23982 | Florida Ave & S Clinton St |
| 23987 | Mansfield Ave & S Yampa St |
| 23988 | Mansfield Ave & S Yampa St |
| 23993 | Huron St & Switzer Ln |
| 23994 | Huron St & Switzer Ln |
| 23998 | Baseline Rd & Gold Hill Dr |
| 23999 | Baseline Rd & Gold Hill Dr |
| 24000 | 5200 Block S Wadsworth Blvd |
| 24001 | 5200 Block S Wadsworth Blvd |
| 24002 | Smoky Hill Rd & S Biscay Cir |
| 24003 | Smoky Hill Rd & S Biscay Cir |
| 24004 | W Alameda Ave & S Kipling St |
| 24006 | S Reservoir Rd & S Flanders St |
| 24007 | S Reservoir Rd & S Flanders St |
| 24011 | Yale Ave & S Blackhawk St |
| 24015 | Union Ave & S DTC Blvd  {2nd Pass} |
| 24065 | S Peoria St & Kansas Pl |
| 24068 | S Buckley Rd & Alameda Pkwy |
| 24069 | 59th Ave & Logan Ct |
| 24070 | Kipling St & W 86th Pkwy |
| 24071 | Kipling St & W 86th Pkwy |
| 24091 | S Ceylon Way & Floyd Ave |
| 24092 | Peoria St & 51st Ave |
| 24116 | Peoria St & 51st Ave |
| 24117 | Peoria St & Andrews Dr |
| 24118 | 51st Ave & Scranton St |
| 24121 | 51st Ave & Scranton St |
| 24123 | Airport Blvd & Centretech Pkwy |
| 24126 | S DTC Blvd & Tufts Ave |
| 24155 | W 38th Ave & Kipling St (Fs |
| 24158 | W Colfax Ave & Colorado Mills Blvd |
| 24159 | W Colfax Ave & Colorado Mills Pkwy |
| 24160 | W Colfax Ave & Denver West Blvd |
| 24161 | W Colfax Ave & Indiana St |
| 24172 | 4200 Block 9th Ave |
| 24176 | S Broadway & W Fremont Pl |
| 24177 | S Broadway & W Fremont Pl |
| 24197 | W 104th Ave & Federal Blvd |
| 24198 | W 104th Ave & Zuni St |
| 24204 | W 104th Ave & Bryant St |
| 24221 | 120th Ave & Irma Dr |
| 24222 | 120th Ave & Sylvia Dr |
| 24223 | 120th Ave & Washington St |
| 24224 | 120th Ave & Irma Dr |
| 24225 | 120th Ave & Sylvia Dr |
| 24251 | Broadway & Walnut St |
| 24252 | Broadway & Walnut St |
| 24253 | Front Range Ave & Broadway |
| 24256 | Gillaspie Ave & Britting Ave |
| 24257 | Gillaspie Ave & Armer Ave |
| 24261 | Garrison St & W 61st Ave |
| 24272 | Huron St & W 118th Ave |
| 24273 | Huron St & W 119th Ave |
| 24276 | 6900 Block S Tucson Way |
| 24277 | 6900 Block S Tucson Way |
| 24338 | 40th Ave & Memphis Ct |
| 24339 | 40th Ave & Lewiston St |
| 24344 | Bridge St & Sierra St |
| 24345 | Bridge St & 42nd St |
| 24349 | Wadsworth Pkwy & W 102nd Ave |
| 24350 | Wadsworth Pkwy & W 102nd Ave |
| 24352 | 32nd Ave & Lewiston St |
| 24353 | 32nd Ave & Lewiston St |
| 24357 | W Bowles Ave & S Ames St |
| 24360 | Airport Blvd & Alameda Dr |
| 24371 | Mariposa St & W 8th Ave |
| 24392 | W Exposition Ave & S Mariposa Way |
| 24393 | W Virginia Ave & S Lipan St |
| 24394 | S Jason St & W Exposition Ave |
| 24395 | 800 Block S Jason St |
| 24396 | 900 Block S Jason St |
| 24397 | Washington Ave & 10th St |
| 24398 | Ford St & 13th St |
| 24402 | 900 Block S Jason St |
| 24403 | 800 Block S Jason St |
| 24404 | S Jason St & W Exposition Ave |
| 24405 | W Virginia Ave & S Lipan St |
| 24406 | W Exposition Ave & S Lipan St |
| 24412 | Washington Ave & 16th St |
| 24413 | Washington Ave & 13th St |
| 24415 | Jackson St & 17th St |
| 24422 | 51st Ave & Tucson Way |
| 24423 | 51st Ave & Upton Ct |
| 24424 | Uvalda St & 51st Ave |
| 24425 | Uvalda St & 55th Ave |
| 24426 | Uvalda St & Tulsa Way |
| 24427 | Uvalda St & Elmendorf Pl |
| 24430 | S Prince St & W Alamo Ave Gate F |
| 24431 | S Quebec St & Lincoln Ave |
| 24434 | Lincoln St & 4th Ave |
| 24435 | Twin Forks PnR |
| 24436 | Buchanan Pl & Dunkirk St |
| 24438 | Commerce City & 72nd Station Gate D |
| 24441 | 500 Block N 111th St |
| 24442 | 500 Block N 111th St |
| 24458 | Navajo St & W 35th Ave |
| 24459 | Navajo St & W 34th Ave |
| 24460 | S Broadway & Southpark Dr |
| 24461 | S Broadway & Southpark Dr |
| 24462 | Arkansas Ave & S Potomac St |
| 24463 | Arkansas Ave & S Wheeling Way |
| 24470 | Lowry Blvd & Alton Way |
| 24510 | Tower Rd & 19th Ave |
| 24511 | Tower Rd & 22nd Pl |
| 24512 | Tower Rd & 32nd Pkwy |
| 24513 | Tower Rd & 45th Ave |
| 24514 | Tower Rd & Green Valley Ranch Blvd |
| 24515 | Tower Rd & 63rd Ave |
| 24517 | Tower Rd & 68th Ave |
| 24518 | Tower Rd & 63rd Ave |
| 24519 | Tower Rd & 22nd Ave |
| 24520 | Tower Rd & 19th Ave |
| 24521 | Airport Blvd & Colfax Ave |
| 24525 | W 44th Ave & Zenobia St |
| 24526 | Sable Blvd & 144th Ave |
| 24527 | Sable Blvd & 136th Ave |
| 24528 | Sable Blvd & 132nd Ave |
| 24529 | Sable Blvd & 120th Ave |
| 24530 | Sable Blvd & 120th Ave |
| 24531 | Sable Blvd & 132nd Ave |
| 24532 | Sable Blvd & 136th Ave |
| 24533 | Sable Blvd & 144th Ave |
| 24570 | W Coal Mine Ave & Moore St |
| 24571 | W Coal Mine Ave & W Peakview Dr |
| 24572 | W Coal Mine Ave & S Quail St |
| 24573 | W Coal Mine Ave & S Simms St |
| 24574 | West Coal Mine Ave & South Van Gordon Way |
| 24575 | W Coal Mine Ave & S Ward St |
| 24577 | W Coal Mine Ave & W Coal Mine Dr |
| 24578 | W Coal Mine Ave & W Bowles Ave |
| 24579 | W Bowles Ave & W Coal Mine Ave |
| 24580 | W Bowles Ave & S Wright St |
| 24581 | W Bowles Ave & S Union St |
| 24582 | W Bowles Ave & S Simms St |
| 24583 | W Bowles Ave & S Quail St |
| 24584 | W Bowles Ave & S Oak St |
| 24591 | Downtown Boulder Station Gate F |
| 24601 | S Picadilly St & Progress Ave |
| 24602 | Picadilly Rd & S Malaya Way |
| 24603 | S Picadilly St & Berry Ave |
| 24604 | S Picadilly St & Berry Ave |
| 24605 | S Picadilly Rd & S Netherland St |
| 24606 | S Picadilly Rd & S Riviera Way |
| 24607 | S Picadilly St & Progress Ave |
| 24608 | N 111th St & Beacon Hill Dr |
| 24618 | Tower Rd & 56th Ave |
| 24619 | Tower Rd & 56th Ave |
| 24620 | South Boulder Rd & Hwy 42 |
| 24630 | Colfax Ave & Zeno St |
| 24645 | Highlands Ranch Pkwy & Foothills Canyon Blvd |
| 24646 | Highlands Ranch Pkwy & Westridge Knolls Ave |
| 24647 | W Highlands Ranch Pkwy & Kendrick Castillo Way |
| 24648 | Highlands Ranch Pkwy & Ridgeline Blvd |
| 24661 | S University Blvd & Highlands Ranch Pkwy |
| 24662 | S University Blvd & Teal Ridge Ct |
| 24663 | S University Blvd & S Cresthill Ln |
| 24664 | S University Blvd & S Crosspointe Dr |
| 24671 | S University Blvd & S Crosspointe Dr |
| 24672 | S University Blvd & S Cresthill Ln |
| 24673 | S University Blvd & Teal Ridge Ct |
| 24674 | S University Blvd & S Colorado Blvd |
| 24699 | 32nd Ave & Jasper St |
| 24700 | 32nd Ave & Jasper St |
| 24701 | 40th Ave & Airport Way |
| 24702 | 40th Ave & 40th Cir E |
| 24703 | 32nd Ave & Chambers Rd |
| 24706 | Washington St & 68th Ave |
| 24707 | Washington St & 68th Ave |
| 24716 | S Colorado Blvd & Colorado Center Dr |
| 24726 | S 50th Ave & Golden Eagle Pkwy |
| 24727 | S 50th Ave & Golden Eagle Pkwy |
| 24735 | 32nd Ave & Airport Cir |
| 24736 | 32nd Ave & Ouray St |
| 24781 | S Boston St & Peakview Ave |
| 24782 | S Boston St & Peakview Ave |
| 24788 | Commerce City & 72nd Station Gate C |
| 24811 | Huron St & W 104th Ave |
| 24817 | W Bowles Ave & W Grant Ranch Blvd |
| 24826 | CO 119 & Monarch Rd |
| 24827 | CO 119 & Monarch Rd |
| 24828 | 16200 Block Green Valley Ranch Blvd |
| 24829 | Green Valley Ranch Blvd & Memphis St |
| 24831 | Holly St & 36th Ave |
| 24832 | Holly St & 36th Ave |
| 24833 | Bent Way & Dry Creek Dr |
| 24834 | Dry Creek Dr & Nelson Rd |
| 24835 | Nelson Rd & Dry Creek Dr |
| 24839 | W Church Ave & S Santa Fe Dr |
| 24840 | S 50th Ave & Nighthawk Pkwy |
| 24841 | S 50th Ave & Southern St |
| 24846 | Lincoln Ave & Jefferson Pkwy |
| 24847 | Lincoln Ave & Jefferson Pkwy |
| 24848 | Yarmouth Ave & 15th St |
| 24855 | Lincoln Ave & Dransfeldt Rd |
| 24857 | S Allison Pkwy & W Virginia Ave Gate B |
| 24858 | S Allison Pkwy & W Virginia Ave Gate A |
| 24868 | Harlan St & W 92nd Ave |
| 24870 | 44th Ave & Cornish Way |
| 24871 | 44th Ave & Cornish Way |
| 24872 | US 85 & 112th Ave |
| 24873 | US 85 & 112th Ave |
| 24880 | Highlands Ranch Pkwy & S Santa Fe Dr |
| 24882 | Evans Station |
| 24886 | Ken Caryl PnR Gate A |
| 24888 | Oxford - City of Sheridan Station |
| 24889 | W Oxford Ave & S Federal Blvd |
| 24890 | Englewood Station |
| 24892 | Oxford - City of Sheridan Station |
| 24894 | Littleton / Downtown Station |
| 24896 | Littleton / Mineral Ave Station |
| 24900 | W Grant Ranch Blvd & W Bowles Ave |
| 24919 | Highlands Ranch Town Center PnR Gate A |
| 24921 | W Bowles Ave & Wood Sorrel Dr |
| 24922 | W Bowles Ave & Bellflower Dr |
| 24923 | W Bowles Ave & Laurel Pl |
| 24924 | W Bowles Ave & Lupine Dr |
| 24925 | W Bowles Ave & Shasta Cir |
| 24926 | W Bowles Ave & S Sheridan Blvd |
| 24941 | Highlands Ranch Pkwy & Rosewalk Dr |
| 24942 | Highlands Ranch Pkwy & Rosewalk Dr |
| 24943 | Highlands Ranch Pkwy & Boardwalk Dr |
| 24944 | Highlands Ranch Pkwy & White Oak Ln |
| 24945 | Highlands Ranch Pkwy & Westridge Pkwy |
| 24946 | Highlands Ranch Pkwy & Wildcat Reserve Pkwy |
| 24947 | Ridgeline Blvd & Highlands Ranch Pkwy |
| 24949 | Highlands Ranch Pkwy & Broadway |
| 24950 | Highlands Ranch Pkwy & Ridgeglen Way |
| 24951 | Highlands Ranch Pkwy & Longfellow Ln |
| 24952 | Highlands Ranch Pkwy & Burntwood Way |
| 24953 | Highlands Ranch Pkwy & S Ranch Rd |
| 24954 | Highlands Ranch Pkwy & Venneford Ranch Rd |
| 24959 | Highlands Ranch Pkwy & Clairton Dr |
| 24960 | Highlands Ranch Pkwy & S University Blvd |
| 24961 | Highlands Ranch Pkwy & Montclair Dr |
| 24962 | Highlands Ranch Pkwy & Venneford Ranch Rd |
| 24963 | Highlands Ranch Pkwy & Windsor Way |
| 24964 | Highlands Ranch Pkwy & Burntwood Way |
| 24965 | Highlands Ranch Pkwy & Longfellow Ln |
| 24966 | Highlands Ranch Pkwy & Ridgeglen Way |
| 24968 | Highlands Ranch Pkwy & Lucent Blvd |
| 24969 | Highlands Ranch Pkwy & Desert Willow Rd |
| 24970 | Highlands Ranch Pkwy & Foothills Canyon Blvd |
| 24971 | Highlands Ranch Pkwy & Spring Hill Pkwy |
| 24972 | Highlands Ranch Pkwy & Deer Creek St |
| 24973 | Highlands Ranch Pkwy & White Oak Ln |
| 24974 | Highlands Ranch Pkwy & Boardwalk Dr |
| 24975 | Highlands Ranch Pkwy & Bucknell Dr E |
| 24976 | Highlands Ranch Pkwy & Bucknell Dr W |
| 24987 | Evans Station Gate A |
| 24990 | W Oxford Ave & S Federal Blvd |
| 24997 | Highlands Ranch Pkwy & S Broadway |
| 25000 | W Crestline Ave & S Wadsworth Blvd |
| 25001 | 7600 Block West Grant Ranch Blvd |
| 25002 | W Grant Ranch Blvd & S Saulsbury Way |
| 25003 | W Grant Ranch Blvd & S Reed Way |
| 25004 | W Grant Ranch Blvd & W Prentice Ave |
| 25005 | W Grant Ranch Blvd & W Dorado Dr W |
| 25006 | W Grant Ranch Blvd & S Newland Way |
| 25007 | W Grant Ranch Blvd & S Lamar Pl |
| 25008 | W Grant Ranch Blvd & W Sumac Ave |
| 25009 | W Grant Ranch Blvd & S Jay Cir E |
| 25011 | W Grant Ranch Blvd & W Dorado Dr E |
| 25012 | W Grant Ranch Blvd & W Dorado Dr E |
| 25013 | W Grant Ranch Blvd & S Jay Cir |
| 25014 | W Grant Ranch Blvd & W Sumac Ave |
| 25015 | W Grant Ranch Blvd & S Lamar Pl |
| 25016 | W Grant Ranch Blvd & S Newland Way |
| 25017 | W Grant Ranch Blvd & W Prentice Ave |
| 25018 | W Grant Ranch Blvd & S Reed Way |
| 25019 | W Grant Ranch Blvd & S Saulsbury Way |
| 25020 | 7700 Block W Grant Ranch Blvd |
| 25021 | W Crestline Ave & S Wadsworth Blvd |
| 25023 | S Inca St & W Dartmouth Ave |
| 25024 | Inca St & W Dartmouth Ave |
| 25025 | W Oxford Ave & S Santa Fe Dr |
| 25026 | W Oxford Ave & S Clay St |
| 25027 | W Oxford Ave & S Eliot St |
| 25028 | W Oxford Ave & S Hooker St |
| 25029 | W Oxford Ave & S Hooker St |
| 25030 | W Oxford Ave & S Decatur St |
| 25031 | W Oxford Ave & S Clay St |
| 25032 | W Oxford Ave & S Natches Ct |
| 25033 | W Oxford Ave & S Navajo St |
| 25034 | S Kalamath St & W Oxford Ave |
| 25035 | S Santa Fe Dr & Midway Dr |
| 25036 | S Santa Fe Dr & Town Center Dr |
| 25040 | Coalton Rd & S Tyler Dr |
| 25041 | Rock Creek Pkwy & Coalton Rd |
| 25042 | Rock Creek Pkwy & Honey Creek Ln |
| 25043 | Rock Creek Pkwy & S 88th St |
| 25044 | Rock Creek Pkwy & Indiana St |
| 25045 | Rock Creek Pkwy & Pitkin St |
| 25046 | US 36 & McCaslin Stn Gate G |
| 25047 | McCaslin Blvd & Century Cir |
| 25050 | McCaslin Blvd & Century Cir |
| 25051 | McCaslin Blvd & Dillon Rd |
| 25052 | US 36 & McCaslin Stn Gate F |
| 25060 | S University Blvd & Crossland Way |
| 25062 | S University Blvd & Crossland Way |
| 25064 | Mountain View PnR |
| 25065 | Commerce City & 72nd Station Gate B |
| 25067 | Rock Creek Pkwy & Pitkin Ave |
| 25068 | Rock Creek Pkwy & Indiana St |
| 25069 | Rock Creek Pkwy & S 88th St |
| 25070 | Rock Creek Pkwy & Coalridge Dr |
| 25071 | Rock Creek Pkwy & Coalton Rd |
| 25072 | Coalton Rd & Summit Blvd |
| 25076 | Flatiron Crossing Mall Ring Rd & Interlocken Blvd |
| 25077 | Flatiron Crossing Mall Ring Rd & Interlocken Blvd |
| 25079 | Rock Creek Pkwy & McCaslin Blvd |
| 25081 | Via Appia & McCaslin Blvd |
| 25082 | McCaslin Blvd & Via Appia |
| 25085 | S University Blvd & S Quebec St |
| 25092 | Lincoln Ave & 3rd St |
| 25093 | Lincoln Ave & Meridian Village Pkwy |
| 25094 | US 287 & Pike Rd |
| 25095 | US 287 & Pike Rd |
| 25116 | Boulder Junction at Depot Square Station Gate S2 |
| 25117 | 30th St & Arapahoe Ave |
| 25121 | 30th St & Aurora Ave |
| 25122 | 30th St & Baseline Rd |
| 25123 | 30th St & Shadow Creek Dr |
| 25136 | W Virginia Ave & S Wadsworth Blvd |
| 25137 | W Virginia Ave & S Wadsworth Blvd |
| 25145 | Commerce City & 72nd Station Gate A |
| 25147 | 48th & Brighton National Western Center Station Gate B |
| 25157 | E Mountain View Ave & Alpine St |
| 25158 | E Mountain View Ave & Independence Dr |
| 25159 | Pace St & Mountain View Ave |
| 25160 | Pace St & E 17th Ave |
| 25161 | Pace St & Red Oak Dr |
| 25166 | Pace St & E 17th Ave |
| 25167 | Pace St & Red Oak Dr |
| 25168 | Mountain View Ave & Pace St |
| 25170 | E Mountain View Ave & Alpine St |
| 25171 | Arapahoe Rd & Forest Park Dr |
| 25172 | Arapahoe Rd & Forest Park Dr |
| 25176 | 30th St & Shadow Creek Dr |
| 25185 | Centennial Blvd & S Broadway |
| 25186 | 8500 Block Alameda Ave |
| 25188 | Chambers Rd & 52nd Ave |
| 25189 | Chambers Rd & 52nd Ave |
| 25193 | Tower Rd & 69th Ave |
| 25199 | Bridge St & Sierra St |
| 25200 | Bridge St & 42nd St |
| 25201 | W 10th Ave & King St |
| 25202 | W 10th Ave & King St |
| 25203 | Broadway & Arapahoe St |
| 25209 | S Downing St & Hampden Ave |
| 25210 | Hampden Ave & S Gilpin St |
| 25211 | Hampden Ave & S Gilpin St |
| 25212 | Hampden Ave & S Sherman St |
| 25220 | Quebec St & Montview Blvd |
| 25221 | Quebec St & 17th Ave |
| 25222 | Quebec St & Colfax Ave |
| 25223 | 11th Ave & Uinta St |
| 25228 | Lowry Blvd & Yosemite St |
| 25230 | Lowry Blvd & Uinta Way |
| 25232 | Lowry Blvd & Rosemary St |
| 25233 | Quebec St & Lowry Blvd |
| 25234 | S Quebec St & Bayaud Ave |
| 25235 | S Quebec St & Alameda Ave |
| 25236 | 800 Block S Quebec St |
| 25237 | S Quebec St & Florida Ave |
| 25238 | S Quebec St & Evans Ave |
| 25240 | Yale Ave & S Quebec St |
| 25241 | Yale Ave & S Sidney Ct |
| 25243 | S Syracuse Way & S Whiting Way |
| 25244 | S Syracuse Way & S Xeric Ct |
| 25245 | S Yosemite St & Eastman Ave |
| 25246 | S Yosemite St & Jefferson Ave |
| 25247 | S Yosemite St & Lehigh Ave |
| 25248 | S Yosemite St & Mansfield Ave |
| 25249 | S Yosemite St & Lehigh Ave |
| 25250 | S Yosemite St & Jefferson Ave |
| 25251 | S Yosemite St & Eastman Ave |
| 25252 | S Syracuse Way & S Xeric Ct |
| 25253 | Yale Ave & S Syracuse Way |
| 25254 | S Syracuse Way & S Whiting Way |
| 25255 | Yale Ave & S Sidney Ct |
| 25256 | S Quebec St & Harvard Ave |
| 25257 | S Quebec St & Iliff Ave |
| 25258 | S Quebec St & S Parker Rd |
| 25259 | S Quebec St & Alameda Ave |
| 25260 | S Quebec St & Bayaud Ave |
| 25261 | Lowry Blvd & Quebec St |
| 25262 | Lowry Blvd & Rosemary St |
| 25263 | Lowry Blvd & Fairmount Dr |
| 25264 | Lowry Blvd & Uinta Way |
| 25270 | 11th Ave & Yosemite St |
| 25271 | 11th Ave & Uinta Way |
| 25272 | Quebec St & Colfax Ave |
| 25273 | Quebec St & 17th Ave |
| 25274 | S Quebec St & Harvard Ave |
| 25275 | S Yosemite St & Hampden Ave |
| 25276 | S Yosemite St & Hampden Ave |
| 25277 | Yale Ave & S Quebec St |
| 25291 | Lowry Blvd & Alton Way |
| 25292 | 9100 Block Lowry Blvd |
| 25293 | Lowry Blvd & Yosemite Way |
| 25295 | 11th Ave & Xanthia St |
| 25299 | 11th Ave & Yosemite St |
| 25309 | S Quebec St & Jewell Ave |
| 25310 | S Quebec St & Jewell Ave |
| 25312 | S Allison Pkwy & W Alameda Ave |
| 25313 | S Allison Pkwy & W Alameda Ave |
| 25314 | S Public Rd & Miners Dr |
| 25315 | S Public Rd & Miners Dr |
| 25316 | S Quebec St & Cherry Creek S Dr |
| 25317 | S Quebec St & Cherry Creek S Dr |
| 25318 | S Parker Rd & Twentymile Rd |
| 25319 | S Parker Rd & Hilltop Rd |
| 25324 | Brighton Blvd & 38th St |
| 25325 | 28th St & Spruce St |
| 25328 | Leetsdale Dr & S Quebec St |
| 25331 | US 36 & Flatiron Station Gate D |
| 25332 | US 36 & Flatiron Station Gate B |
| 25338 | S Adams St & Ellsworth Ave |
| 25341 | Airport Rd & Buckthorn Dr |
| 25342 | 1000 Block Airport Rd |
| 25343 | 1000 Block Airport Rd |
| 25344 | Airport Rd & Buckthorn Dr |
| 25357 | Alameda Ave & S Sable Blvd |
| 25360 | 2000 Block W Oxford Ave |
| 25361 | 2000 Block W Oxford Ave |
| 25363 | W Mississippi Ave & S Sheridan Blvd |
| 25368 | W 58th Ave & Kipling Pkwy |
| 25371 | S Quebec St & Evans Ave |
| 25372 | Colfax Ave & Zeno St |
| 25373 | Colfax Ave & Tower Rd |
| 25387 | Kipling St & W 82nd Ln |
| 25409 | W 8th Ave & Bryant St |
| 25415 | Auraria Pkwy & 7th St |
| 25416 | Auraria Pkwy & 7th St |
| 25419 | 30th St & Bixby Ave |
| 25427 | Auraria West Station |
| 25428 | Empower Field at Mile High Station |
| 25429 | Ball Arena / Elitch Gardens Station |
| 25430 | Union Station Track 11 |
| 25431 | Auraria West Station |
| 25432 | Empower Field at Mile High Station |
| 25433 | Ball Arena / Elitch Gardens Station |
| 25434 | Union Station Track 12 |
| 25435 | Evans Station |
| 25436 | Englewood Station |
| 25437 | Oxford - City of Sheridan Station |
| 25438 | Littleton / Downtown Station |
| 25439 | Littleton / Mineral Ave Station |
| 25443 | Yale Ave & Helena Way |
| 25444 | Broadway & Marine St |
| 25447 | Dahlia St & 60th Ave |
| 25448 | Wadsworth Pkwy & W 116th Cir |
| 25449 | Wadsworth Pkwy & W 116th Cir |
| 25451 | Quebec St & 36th Ave |
| 25454 | S Federal Blvd & W Grand Ave |
| 25465 | 30th St & Colorado Ave |
| 25471 | Tower Rd & 71st Ave |
| 25472 | Tower Rd & 71st Ave |
| 25476 | Yale Ave & S Elkhart St |
| 25477 | W 32nd Ave & Vallejo St |
| 25479 | 40th Ave & Chambers Rd |
| 25480 | 40th Ave & Andrews Dr |
| 25483 | 20200 Block Smoky Hill Rd |
| 25484 | 20200 Block Smoky Hill Rd |
| 25488 | Lincoln & Jordan PnR |
| 25492 | Syracuse St & 36th Ave |
| 25493 | 36th Ave & Quebec St |
| 25504 | Kittredge St & 48th Ave |
| 25505 | Kittredge St & 53rd Ave |
| 25506 | 53rd Ave & 51st Pl |
| 25507 | 53rd Ave & Idalia St |
| 25508 | 53rd Ave & Chambers Rd |
| 25509 | 53rd Ave & Idalia St |
| 25510 | 53rd Ave & Kittredge St |
| 25511 | Chambers Rd & Gateway Ave Farside |
| 25520 | W 64th Ave & Ward Rd |
| 25536 | Via Appia & Nighthawk Cir |
| 25537 | Rock Creek Pkwy & McCaslin Blvd |
| 25542 | W 112th Ave & Decatur St |
| 25543 | W 112th Ave & Decatur Dr |
| 25549 | Alameda Ave & S Williams St |
| 25550 | Alameda Ave & S Vine St |
| 25551 | Alameda Ave & S Vine St |
| 25552 | Alameda Ave & S Williams St |
| 25555 | W Bowles Ave & S Lowell Blvd |
| 25557 | S Lewiston Way & S Parker Rd |
| 25559 | Arapahoe Rd & S Parker Rd |
| 25560 | Colfax Station |
| 25561 | Colfax Ave & Fitzsimons Pkwy |
| 25562 | S Lincoln St & Girard Ave |
| 25563 | 104th Ave & Reunion Pkwy |
| 25564 | 104th Ave & Reunion Pkwy |
| 25586 | S University Blvd & Alameda Ave |
| 25597 | Central Park Blvd & 26th Ave |
| 25598 | Central Park Blvd & 26th Ave |
| 25599 | Central Park Blvd & 29th Ave |
| 25600 | W 8th Ave & Wyandot St |
| 25602 | Ridgeline Blvd & Highlands Ranch Pkwy |
| 25603 | 8600 Block Webster Dr |
| 25608 | Clover Basin Dr & S Hover St |
| 25609 | Lashley St & Mt Evans Dr |
| 25610 | S Pratt Pkwy & Delaware Ave |
| 25611 | Clover Basin Dr & S Fordham St |
| 25612 | Clover Basin Dr & Larkspur Dr |
| 25613 | Airport Rd & Clover Basin Dr |
| 25619 | Miller Dr & Pike Rd |
| 25621 | Pike Rd & S Sunset St |
| 25622 | Pike Rd & Ridgeview Dr |
| 25623 | Pike Rd & Kristy Ct |
| 25624 | Pike Rd & S Main St |
| 25625 | S Collyer St & Countryside Estates |
| 25626 | Quebec Ave & Kestrel Ln |
| 25627 | Quail Rd & S Emery St |
| 25633 | S Main St & 1st Ave |
| 25634 | Quail Rd & S Main St |
| 25635 | Quail St & S Emery St |
| 25636 | S Emery St & Quebec Ave |
| 25637 | Pike Rd & S Main St |
| 25638 | Pike Rd & S Coffman St |
| 25639 | Pike Rd & Ridgeview Dr |
| 25646 | 21st Ave & Francis St |
| 25648 | Hover St & 17th Ave |
| 25650 | Lashley St & Empson Dr |
| 25653 | Kimbark St & Longs Peak Ave |
| 25654 | Lashley St & Mt Evans Dr |
| 25655 | Lashley St & E 15th Ave |
| 25657 | Francis St & 10th Ave |
| 25658 | Clover Basin Dr & S Fordham St |
| 25662 | Jay Rd & 51st St |
| 25663 | Jay Rd & 47th St |
| 25664 | Jay Rd & Saint Croix St |
| 25665 | Jay St & 30th St |
| 25666 | 28th St & Jay Rd |
| 25667 | 28th St & Palo Pkwy |
| 25668 | 3900 Block 28th St |
| 25669 | 28th St & Jay Rd |
| 25670 | Jay Rd & 28th St |
| 25671 | Jay Rd & 30th St |
| 25672 | Jay Rd & Saint Croix St |
| 25673 | Jay Rd & 47th St |
| 25674 | Jay Rd & 51st St |
| 25675 | Clover Basin Dr & Dry Creek Dr |
| 25676 | Centennial Blvd & Plaza Dr |
| 25678 | 48th & Brighton National Western Center Station Gate A |
| 25683 | Quebec St & Lowry Blvd |
| 25692 | S Simms St & W Temple Dr |
| 25693 | S Simms St & W Temple Dr |
| 25696 | 40th Ave & Kittridge St |
| 25697 | 40th Ave & 40th Cir W |
| 25712 | Lincoln Ave & Park Meadows Dr |
| 25725 | 10300 Block Park Meadows Dr |
| 25726 | 10400 Block Park Meadows Dr |
| 25727 | Park Meadows Dr & Lincoln Ave Nearside |
| 25730 | 10300 Block Park Meadows Dr |
| 25735 | S Chambers Rd & Belleview Ave |
| 25736 | S Chambers Rd & Crestline Ave |
| 25737 | Chambers Rd & S Chambers Rd |
| 25738 | S Parker Rd & Orchard Rd |
| 25739 | Crown Crest Blvd & S Parker Rd |
| 25740 | S Parker Rd & Lincoln Ave |
| 25741 | Dransfeldt Rd & Lincoln Ave |
| 25742 | Dransfeldt Rd & Progress Ln |
| 25746 | Mainstreet & S Parker Rd |
| 25750 | Drasnfeldt Rd & Plaza Dr |
| 25751 | Dransfeldt Rd & Progress Ln |
| 25752 | S Parker Rd & Orchard Rd |
| 25753 | S Chambers Rd & S Parker Rd |
| 25754 | S Chambers Rd & Crestline Ave |
| 25755 | S Chambers Rd & Smoky Hill Rd |
| 25756 | S Chambers Rd & Pheasant Run Pkwy |
| 25757 | S Chambers Rd & Pheasant Run |
| 25758 | W Mosier Pl & S Quivas St |
| 25774 | Quebec St & 53rd Pl |
| 25775 | Quebec St & 53rd Pl |
| 25777 | Park Meadows Center Dr & S Chester St |
| 25782 | CO 119 & Chapman Dr |
| 25783 | CO 119 & Chapman Dr |
| 25785 | Yarmouth Ave & 13th St |
| 25786 | Yarmouth Ave & 15th St |
| 25787 | Yarmouth Ave & 17th St |
| 25789 | W Colfax Ave & Kipling St |
| 25791 | Tower Rd & Smith Rd |
| 25792 | Tower Rd & Smith Rd |
| 25793 | Virginia Ave & S Monaco Pkwy |
| 25794 | Dransfeldt Rd & Mainstreet |
| 25795 | S Dransfeldt Rd & Twenty Mile Rd |
| 25796 | Twenty Mile Rd & Pavillion Dr |
| 25797 | S Parker Rd & Mainstreet |
| 25798 | Twenty Mile Rd & Dransfeldt Rd |
| 25799 | S Dransfeldt Rd & Twenty Mile Rd |
| 25801 | Exposition Ave & S Blackhawk St |
| 25802 | Exposition Ave & S Sable Blvd |
| 25804 | Tower Rd & 40th Ave |
| 25805 | Tower Rd & 38th Ave |
| 25812 | Tower Rd & Colfax Ave |
| 25814 | Kittredge St & 51st Ave |
| 25815 | Kittredge St & 51st Ave |
| 25819 | Coalton Rd & S Summit Blvd West |
| 25820 | Coalton Rd & W Flatirons Crossing Dr |
| 25824 | S Saulsbury St & W Alaska Dr |
| 25826 | W Virginia Ave & S Teller St |
| 25829 | S Parker Rd & Mississippi Ave Nearside |
| 25837 | Brighton Blvd & 35th St |
| 25838 | Platte Maintenance Lot |
| 25839 | Brighton Blvd & 35th St |
| 25843 | Morrison Rd & W Kentucky Ave |
| 25845 | South Boulder Rd & Garfield Ave |
| 25853 | Airport Rd & Nelson Rd |
| 25861 | Morrison Rd & W Ohio Ave |
| 25862 | Morrison Rd & S Raleigh St |
| 25863 | Morrison Rd & S Patton Ct |
| 25864 | Morrison Rd & S Osceola St |
| 25867 | Morrison Rd & S Osceola St |
| 25868 | Morrison Rd & S Quitman St |
| 25869 | Morrison Rd & S Stuart St |
| 25870 | Morrison Rd & S Utica St |
| 25875 | CO 119 & S Hover St |
| 25876 | CO 119 & S Hover St |
| 25877 | Miller Dr & Pike Rd |
| 25878 | Bridge St & S Telluride St |
| 25879 | Bridge St & N Telluride St |
| 25880 | Park Meadows Dr & S Quebec St |
| 25881 | Park Meadows Dr & S Quebec St |
| 25882 | Thomas Jefferson High School |
| 25884 | Theatre District/Convention Ctr Station |
| 25889 | Campus Dr & US 287 |
| 25890 | Exempla Cir & Entrance 3 |
| 25892 | Exempla Cir & Public Rd |
| 25896 | Exempla Cir & Public Rd |
| 25897 | Exempla Cir & Entrance 3 |
| 25898 | Campus Dr & US 287 |
| 25900 | US 287 & South Pointe Dr |
| 25901 | US 287 & Campus Dr |
| 25903 | Lafayette PnR Gate B |
| 25905 | Park Meadows Mall |
| 25924 | Wewatta St & 21st St |
| 25925 | Wewatta St & 21st St |
| 25926 | Decatur St & W 10th Ave |
| 25931 | Centennial Blvd & Plaza Dr |
| 25934 | W Bowles Ave & W Bowles Dr |
| 25951 | 3800 Block W Kenyon Ave |
| 25952 | 3800 Block W Kenyon Ave |
| 25959 | 69th Ave & Locust St |
| 25960 | 69th Ave & Leyden St |
| 25969 | Eastlake & 124th Station Gate B |
| 25972 | Manhattan Cir & South Boulder Rd |
| 25973 | Lincoln Station |
| 25974 | Dayton Station |
| 25978 | Southmoor Station |
| 25979 | Yale Station |
| 25980 | Colorado Station |
| 25981 | University of Denver Station |
| 25982 | Louisiana & Pearl Station |
| 25983 | Orchard Station |
| 25987 | Nine Mile Station |
| 25988 | County Line Station |
| 25989 | Dry Creek Station |
| 25990 | Arapahoe at Village Center Station |
| 25991 | Belleview Station |
| 25995 | Chenango Ave & S Liverpool Cir |
| 25996 | Chenango Ave & S Jebel St |
| 25997 | Chenango Ave & S Himalaya St |
| 25998 | Chenango Ave & S Himalaya St |
| 25999 | Chenango Ave & S Jericho St |
| 26000 | Chenango Ave & S Malaya Way |
| 26001 | County Line Rd & S Willow St |
| 26002 | County Line Rd & S Yosemite St |
| 26003 | MLK Blvd & Quebec St |
| 26006 | W Coal Mine Ave & S Zang St |
| 26007 | Ralston Rd & Upham St |
| 26008 | W 58th Ave & Upham St |
| 26011 | Bush St & S 3rd Ave |
| 26012 | Egbert St & S 4th Ave |
| 26013 | Bridge St & Eastgate Village Ent |
| 26014 | Bridge St & Eastgate Village Ent |
| 26015 | Eastlake & 124th Station Gate A |
| 26016 | Hale Pkwy & Clermont St |
| 26017 | 88th Ave & Fish Hatchery Rd |
| 26018 | 88th Ave & Fish Hatchery Rd |
| 26019 | 11th Ave & Willow St |
| 26020 | Wal-Mart @ Salida St & Tower Rd |
| 26038 | W 120th Ave & Lowell Blvd |
| 26039 | 120th Ave & Sheridan Blvd |
| 26040 | W 120th Ave & Main St |
| 26041 | W 120th Ave & Lowell St |
| 26044 | Colfax & Federal Transfer Center Gate C |
| 26050 | Chestnut St & 19th St |
| 26051 | Chestnut St & 19th St |
| 26053 | 11th Ave & Spruce Ct |
| 26054 | 11th Ave & Spruce Ct |
| 26055 | 120th Ave & Chambers Rd |
| 26056 | 120th & Chambers Rd |
| 26058 | Virginia Ave & S Birch St (Ns |
| 26059 | S Quebec St & Park Meadows Dr |
| 26064 | S Yosemite St & Hampden Ave |
| 26065 | Yale Ave & S Eudora St |
| 26066 | S Tamarac Pkwy & Quincy Ave |
| 26071 | Central Park Blvd & 29th Ave |
| 26073 | Central Park Blvd & Verbena St |
| 26075 | Central Park Blvd & Wabash St |
| 26076 | 23rd Ave & Quebec St |
| 26078 | Syracuse St & Montview Blvd |
| 26079 | 23rd Ave & Syracuse St |
| 26080 | 60th Ave & Holly St |
| 26081 | 60th Ave & Kearney St |
| 26082 | Monaco St & 60th Ave |
| 26083 | Monaco St & 62nd Ave |
| 26084 | Monaco St & 63rd Pl |
| 26085 | Monaco St & 63rd Pl |
| 26086 | Monaco St & 62nd Ave |
| 26088 | 60th Ave & Kearney St |
| 26091 | Sheridan Blvd & W 1st Ave |
| 26092 | 104th Ave & Belle Creek Blvd |
| 26093 | 104th Ave & Belle Creek Blvd |
| 26095 | 28th St & Spruce St |
| 26096 | Lee Hill Rd & Broadway |
| 26097 | 19th St & Iris Ave |
| 26100 | Downtown Boulder Station Gate 2 |
| 26101 | Downtown Boulder Station Gate 3 |
| 26102 | Downtown Boulder Station Gate 4 |
| 26104 | Wagon Road PnR Gate D |
| 26106 | Wagon Road PnR Gate F |
| 26108 | Wagon Road PnR Gate H |
| 26109 | Wagon Road PnR Gate B |
| 26110 | Downtown Boulder Station Gate H |
| 26112 | 112th Ave & Frcc |
| 26113 | 112th Ave & Frcc |
| 26121 | Colorado Station Gate A |
| 26124 | S Ceylon St & Hampden Ave |
| 26125 | Hampden Ave & S Ceylon St |
| 26126 | Smoky Hill - Picadilly PnR |
| 26127 | Southlands |
| 26128 | Mainstreet & Jordan Rd |
| 26129 | S Jordan Rd & Mainstreet |
| 26131 | S Jordan Rd & Arapahoe Rd |
| 26132 | Yale Station Gate A |
| 26140 | S Buckley Rd & Smoky Hill Rd |
| 26149 | Colorado Station Gate B |
| 26150 | Colorado Station Gate C |
| 26151 | Colorado Station Gate D |
| 26152 | Colorado Station Gate F |
| 26155 | 40th Ave & Airport Blvd-Gateway Park Stn Gate B |
| 26156 | 40th Ave & Airport Blvd-Gateway Park Stn Gate C |
| 26157 | 40th Ave & Airport Blvd-Gateway Park Stn Gate D |
| 26158 | 40th Ave & Airport Blvd-Gateway Park Stn Gate E |
| 26159 | 40th Ave & Airport Blvd-Gateway Park Stn Gate F |
| 26160 | 40th Ave & Airport Blvd-Gateway Park Stn Gate G |
| 26163 | 40th Ave & Airport Blvd-Gateway Park Stn Gate J |
| 26164 | 40th Ave & Airport Blvd-Gateway Park Stn Gate K |
| 26174 | Englewood Station Gate B |
| 26175 | Englewood Station Gate C |
| 26176 | Englewood Station Gate D |
| 26178 | Englewood Station Gate F |
| 26179 | Englewood Station Gate G |
| 26180 | Englewood Station Gate H |
| 26182 | Littleton / Mineral Station Gate D |
| 26184 | S Federal Blvd & W Evans Ave Gate B |
| 26186 | S Federal Blvd & W Evans Ave Gate D |
| 26187 | Arapahoe at Village Center Station Gate C |
| 26189 | Arapahoe at Village Center Station Gate E |
| 26193 | Nine Mile Station Gate B |
| 26194 | Nine Mile Station Gate C |
| 26195 | Nine Mile Station Gate D |
| 26196 | Nine Mile Station Gate F |
| 26197 | Nine Mile Station Gate G |
| 26198 | Nine Mile Station Gate H |
| 26199 | Nine Mile Station Gate J |
| 26200 | S Broadway & W Rafferty Gardens Ave |
| 26201 | 23rd Ave & Syracuse St |
| 26203 | 28th St & Arapahoe Ave |
| 26204 | 28th St & Taft Dr |
| 26205 | 28th St & College Ave |
| 26206 | 28th St & Sundown La |
| 26207 | 104th Ave & Blackhawk St |
| 26208 | 104th Ave & Blackhawk St |
| 26209 | South Boulder Rd & Hays Dr |
| 26210 | 28th St & Colorado Ave |
| 26211 | S Simms St & S Ward St |
| 26212 | S Simms St & W Cooper Ave |
| 26213 | 16th Ave & Aurora Ct |
| 26214 | 16th Ave & Aurora Ct |
| 26220 | W 120th Ave & Lamar St |
| 26221 | W 120th Ave & Ash St |
| 26222 | W 120th Ave & Chase St |
| 26224 | W 120th Ave & Bradburn Blvd |
| 26226 | W 120th Ave & Federal Blvd |
| 26227 | W 120th Ave & Zuni St |
| 26229 | W 120th Ave & Mariposa St |
| 26230 | W 120th Ave & Pecos St |
| 26231 | W 120th Ave & Zuni St |
| 26232 | W 120th Ave & Federal Blvd |
| 26234 | W 120th Ave & Sheridan Blvd |
| 26235 | W 120th Ave & Perry St |
| 26236 | W 120th Ave & Chase St |
| 26237 | W 120th Ave & Ash St |
| 26238 | W 120th Ave & Spader Way |
| 26239 | Huron St & W 114th Ave |
| 26244 | 8700 Block Ridgeline Blvd |
| 26245 | Ridgeline Blvd & Bluepoint Rd |
| 26246 | Aurora Ct & 16th Ave |
| 26247 | Ridgeline Blvd & Bluepoint Rd |
| 26248 | Bridge St & 45th Ave |
| 26249 | Bridge St & 45th Ave |
| 26250 | 8900 Block Ridgeline Blvd |
| 26254 | Central Park Blvd & 21st Ave |
| 26255 | Central Park Blvd & 23rd Ave |
| 26256 | Alameda Station Gate B |
| 26257 | Alameda Station Gate C |
| 26258 | Alameda Station Gate D |
| 26262 | Highlands Ranch Town Center PnR Gate B |
| 26263 | Highlands Ranch Town Center PnR Gate C |
| 26266 | Littleton Downtown Station Gate B |
| 26268 | Littleton Downtown Station Gate D |
| 26272 | I-25 & Broadway Station Gate A1 |
| 26273 | I-25 & Broadway Station Gate A2 |
| 26274 | I-25 & Broadway Station Gate A3 |
| 26275 | I-25 & Broadway Station Gate A4 |
| 26282 | I-25 & Broadway Station Gate D1 |
| 26285 | I-25 & Broadway Station Gate E1 |
| 26286 | I-25 & Broadway Station Gate E2 |
| 26292 | Arapahoe at Village Center Station Gate B |
| 26293 | Belleview Station Gate A |
| 26294 | Lincoln Station Gate B |
| 26299 | University of Denver Station Gate C |
| 26300 | Evans Station Gate C |
| 26302 | Southmoor Station Gate C |
| 26303 | Southmoor Station Gate D |
| 26304 | Southmoor Station Gate E |
| 26307 | University of Denver Station Gate D |
| 26312 | Southmoor Station Gate F |
| 26315 | 120th Ave & Quebec St |
| 26316 | 120th Ave & Quebec St |
| 26317 | Southmoor Station Gate A |
| 26318 | E 3rd Ave & Lashley St |
| 26319 | E 3rd Ave & Lashley St |
| 26320 | 49th Ave & Pontiac St |
| 26330 | Aurora Metro Center Stn Gate A |
| 26331 | Aurora Metro Center Stn Gate B |
| 26332 | Aurora Metro Center Stn Gate C |
| 26333 | Aurora Metro Center Stn Gate D |
| 26334 | Aurora Metro Center Stn Gate E |
| 26335 | Aurora Metro Center Stn Gate F |
| 26336 | Aurora Metro Center Stn Gate G |
| 26337 | Aurora Metro Center Stn Gate H |
| 26338 | Aurora Metro Center Stn Gate J |
| 26339 | Aurora Metro Center Stn Gate K |
| 26342 | Park Ridge Ave & Main St |
| 26354 | Platte Valley Medical Center |
| 26358 | S Buckley Rd & Progress Ave |
| 26359 | S Buckley Rd & Crestline Ave |
| 26360 | S Buckley Rd & Powers Ave |
| 26361 | S Buckley Rd & S Olathe Way |
| 26362 | S Buckley Rd & Lake Ave |
| 26363 | S Buckley Rd & Maplewood Dr |
| 26364 | S Buckley Rd & Caley Cir |
| 26365 | S Buckley Rd & Peakview Ave |
| 26366 | S Buckley Rd & Peakview Ave |
| 26367 | S Buckley Rd & Caley Cir |
| 26368 | S Buckley Rd & Maplewood Ave |
| 26369 | S Buckley Rd & Lake Ave |
| 26370 | S Buckley Rd & Dorado Dr |
| 26371 | S Buckley Rd & Berry Pl |
| 26372 | S Buckley Rd & Crestline Ave |
| 26373 | S Buckley Rd & Progress Ave |
| 26374 | Smoky Hill Rd & S Versailles Pkwy |
| 26375 | Smoky Hill Rd & S Riviera Way |
| 26376 | Smoky Hill Rd & S Waco St |
| 26377 | Smoky Hill Rd & S Liverpool St |
| 26378 | Smoky Hill Rd & Saddlerock Trails |
| 26379 | Smoky Hill Rd & S Ponderosa Trail |
| 26380 | Yale Ave & S Abilene St |
| 26381 | Yale Ave & S Laredo St |
| 26382 | Yale Ave & Brown Dr |
| 26383 | Salida St & 40th Ave |
| 26384 | 40th Ave & Salida St |
| 26385 | CO 119 & Fordham St |
| 26386 | CO 119 & Fordham St |
| 26393 | Hampden Ave & S Buckley Rd |
| 26394 | Hampden Ave & S Richfield St |
| 26395 | Hampden Ave & S Telluride Way |
| 26396 | Hampden Ave & S Tower Rd |
| 26397 | S Ceylon Way & Floyd Ave |
| 26398 | S Ceylon Way & Eldorado Pl |
| 26399 | S Ceylon Way & Columbia Pl |
| 26400 | S Tower Rd & S Andes Cir |
| 26401 | S Tower Rd & Iowa Dr |
| 26402 | S Tower Rd & Iowa Dr |
| 26403 | S Tower Rd & Mexico Pl |
| 26404 | Hampden Ave & S Tower Rd |
| 26405 | Hampden Ave & S Ventura St |
| 26406 | Hampden Ave & S Telluride St |
| 26407 | Montview Blvd & Peoria St |
| 26408 | Quentin St & 19th Pl |
| 26409 | Quentin St & 17th Pl |
| 26410 | Quentin St & 17th Pl |
| 26411 | Quentin St & 19th Pl |
| 26412 | CO 93 & Mile Post 10 |
| 26413 | CO 93 & Mile Post 10 |
| 26414 | Sable Blvd & Bromley Ln |
| 26415 | Sable Blvd & Bromley Ln |
| 26416 | Fremont Ave & S Blackhawk St |
| 26417 | Fremont Ave & S Eagle St |
| 26418 | S Jordan Rd & Fremont Dr |
| 26419 | S Jordan Rd & Easter Ave |
| 26420 | S Jordan Rd & Dawson Cir |
| 26429 | Arapahoe Rd & S Buckley Rd |
| 26430 | S Jordan Rd & Briarwood Ave |
| 26431 | S Jordan Rd & Easter Ave |
| 26432 | Eagle St & S Jordan Rd |
| 26434 | Fremont Ave & S Blackhawk St |
| 26435 | Tower Rd & 51st Ave |
| 26436 | Tower Rd & 51st Ave |
| 26437 | Lincoln Ave & S Oswego St |
| 26438 | Lincoln Ave & S Oswego St |
| 26439 | Park Meadows Dr & Lincoln Ave Farside |
| 26440 | S Jordan Rd & Rock Brook Blvd |
| 26443 | S Jordan Rd & Clarke Farms Dr N |
| 26444 | S Jordan Rd & Clark Farms South |
| 26445 | Mainstreet & Motsenbocker Rd |
| 26446 | Mainstreet & Twentymile Rd |
| 26448 | Mainstreet & Dransfeldt Rd |
| 26449 | Mainstreet & Twentymile Rd |
| 26450 | Mainstreet & Motsenbocker Rd |
| 26451 | S Jordan Rd & Clarke Farms Dr South |
| 26452 | S Jordan Rd & Clark Farms Dr North |
| 26453 | S Jordan Rd & Rock Brook Blvd |
| 26458 | S Bellaire St & Mexico Ave |
| 26459 | S Bellaire St & Colorado Ave |
| 26460 | Jewell Ave & S Cherry St |
| 26461 | S Dahlia St & Jewell Ave |
| 26462 | S Dahlia St & Pacific Pl |
| 26493 | S Dahlia St & Pacific Pl |
| 26494 | S Dahlia St & Jewell Ave |
| 26495 | Jewell Ave & S Clermont St |
| 26496 | S Bellaire St & Colorado Ave |
| 26497 | S Bellaire St & Mexico Ave |
| 26501 | Smoky Hill Rd & S Telluride St |
| 26525 | Lincoln Ave & 6th St |
| 26566 | US 36 & Church Ranch Station Gate A |
| 26567 | US 36 & Church Ranch Station Gate B |
| 26572 | 17th Pl & Aurora Ct |
| 26613 | Centennial Blvd & S Broadway |
| 26614 | Plaza Dr & Centennial Blvd |
| 26638 | 3rd Ave & Collyer St |
| 26639 | E 3rd Ave & Martin St |
| 26640 | Alpine St & E 4th Ave |
| 26641 | Alpine St & E 5th Ave |
| 26642 | Alpine St & E 5th Ave |
| 26643 | E 3rd Ave & Alpine St |
| 26644 | 3rd Ave & Martin St |
| 26645 | 3rd Ave & Collyer St |
| 26648 | Main St & 23rd Ave |
| 26649 | Main St & Crisman Dr |
| 26651 | Alameda Dr & Alameda Ave |
| 26663 | 21st Ave & Francis St |
| 26664 | MLK Blvd & Ash St |
| 29104 | Theatre District / Convention Center Station |
| 29201 | Public Rd & Viridian Dr |
| 29202 | Public Rd & Viridian Dr |
| 29203 | US 85 & Bridge St PnR |
| 33006 | Syracuse St & 35th Ave |
| 33007 | Syracuse St & 35th Ave |
| 33009 | Clover Basin Dr & Dry Creek Dr |
| 33010 | Lincoln Ave & S Peoria St |
| 33011 | Lincoln Ave & S Peoria St |
| 33012 | Louisiana Ave & S Downing St Farside |
| 33013 | Hampden Ave & S Uravan St |
| 33014 | Hampden Ave & S Uravan St |
| 33015 | Fremont Ave & S Dillon Ct |
| 33016 | Fremont Ave & S Dillon Ct |
| 33017 | 47th Ave & Geneva St |
| 33018 | 47th Ave & Florence St |
| 33019 | Northfield Blvd & Dallas St |
| 33020 | Northfield Blvd & Verbena St |
| 33021 | Northfield Blvd & Uinta St |
| 33022 | Northfield Blvd & Trenton St |
| 33023 | Northfield Blvd & Trenton St |
| 33024 | Northfield Blvd & Uinta St |
| 33025 | Northfield Blvd & Verbena St |
| 33026 | Northfield Blvd & Dallas St |
| 33027 | 47th Ave & Florence St |
| 33028 | 47th Ave & Geneva St |
| 33030 | Quebec St & 54th Pl |
| 33031 | Quebec St & 54th Pl |
| 33032 | Quebec St & 53rd Pl |
| 33033 | 120th Ave & Brighton Rd |
| 33034 | 120th Ave & Brighton Rd |
| 33035 | W 120th Ave & Vrain St |
| 33037 | W 112th Ave & Irving Dr |
| 33039 | 40th Ave & Airport Blvd |
| 33044 | Buchanan Pl & Ensenada St |
| 33045 | 70th Ave & Pontiac St |
| 33046 | Poplar St & Poplar Ct |
| 33047 | Poplar St & Poplar Ct |
| 33048 | Poplar St & 72nd Ave |
| 33049 | Poplar St & 72nd Ave |
| 33054 | W Jewell Ave & S Depew St |
| 33056 | Via Appia & Church Ln |
| 33059 | 9200 Block Northfield Blvd |
| 33060 | Northfield Blvd & Beeler St |
| 33070 | Louisiana Ave & S Logan St |
| 33075 | Quentin St & 16th Ave |
| 33101 | 2000 Block S Quebec Way |
| 33102 | 2000 Block S Quebec Way |
| 33103 | Virginia Ave & Birch St |
| 33104 | 104th Ave & Revere St |
| 33105 | Ivy St & 72nd Ave |
| 33106 | Ivy St & 72nd Ave |
| 33107 | Kearney St & 74th Ave |
| 33108 | Kearney St & 74th Ave |
| 33109 | US 287 & Arapahoe Rd |
| 33110 | US 287 & Arapahoe Rd |
| 33113 | Aurora Ct & 17th Ave |
| 33120 | Holly St & 56th Ave |
| 33121 | 58th Ave & Glencoe Ct |
| 33122 | 58th Ave & Glencoe Ct |
| 33127 | S Aurora Pkwy & Smoky Hill Rd |
| 33128 | Smoky Hill Rd & S Aurora Pkwy |
| 33149 | Alameda Ave & S Colorado Blvd Nearside |
| 33152 | Holly St & 58th Ave |
| 33153 | Brighton Rd & 88th Ave |
| 33154 | Baseline Rd & Anna Thomas Pkwy |
| 33155 | Baseline Rd & Anna Thomas Pkwy |
| 33157 | 7500 Block Hampden Ave |
| 33158 | Yale Ave & S Clermont St |
| 33164 | Bromley Ln & Tower Rd |
| 33165 | Arapahoe Ave & Foothills Pkwy Farside |
| 33170 | S Wadsworth Blvd & W Byers Pl |
| 33171 | Aurora Ct & 16th Ave |
| 33172 | 104th Ave & Chambers Rd |
| 33173 | 104th Ave & Chambers Rd |
| 33174 | 19th St & Kalmia Ave |
| 33175 | 104th Ave & Revere St |
| 33188 | Chenango Ave & S Picadilly St |
| 33189 | Chenango Ave & S Picadilly St |
| 33193 | Bridge St & N 18th Ave |
| 33194 | S Buckley Rd & Ohio Pl Nearside |
| 33196 | S Syracuse Way & S Uinta St |
| 33197 | W Exposition Ave & S Quivas St |
| 33200 | Erie Community Center |
| 33202 | S Quebec St & Virginia Ave |
| 33203 | S Quebec St & Exposition Ave |
| 33208 | Downing St & Bruce Randolph Ave |
| 33209 | Knox Ct & W 7th Ave |
| 33210 | Knox Ct & 7th Ave |
| 33211 | S Saulsbury St & W Alaska Dr |
| 33212 | W Virginia Ave & S Saulsbury St |
| 33213 | W Virginia Ave & S Vance St |
| 33216 | 400 Block S Vance St |
| 33218 | S Vance St & W Alaska Dr |
| 33219 | 49th Ave & Pontiac St |
| 33220 | S Saulsbury St & W Virginia Ave |
| 33222 | W Dartmouth Ave & S Sheridan Blvd Nearside |
| 33224 | Virginia Ave & S Cherry St |
| 33226 | S University Blvd & Otero Cir |
| 33228 | Peoria St & 11th Ave |
| 33231 | 10th St & Washington Ave |
| 33233 | Front Range Ave & Broadway |
| 33235 | Littleton Downtown Station Gate C |
| 33240 | S Syracuse Way & S Uinta St |
| 33242 | S Chambers Rd & Brookstone Dr |
| 33243 | S Chamber Rd & Brookstone Dr |
| 33246 | Erie Pkwy & Meller St |
| 33247 | Erie Pkwy & Brennan St |
| 33248 | 119th St & Meadow Sweet Farm Pkwy |
| 33249 | 119th St & Pioneer Pl |
| 33250 | Arapahoe Rd & Hawkridge Rd |
| 33256 | Arapahoe Rd & 111th St |
| 33257 | Arapahoe Rd & Hawkridge Rd |
| 33258 | 2800 Block 119th St |
| 33259 | 119th St & Austin Ave |
| 33260 | Erie Pkwy & Brennan St |
| 33261 | Erie Pkwy & Meller St |
| 33262 | Lincoln Ave & Chambers Rd |
| 33266 | 104th Ave & Brighton Rd |
| 33267 | 104th Ave & Brighton Rd |
| 33268 | S Tower Rd & Evans Ave |
| 33269 | S Tower Rd & Evans Ave |
| 33277 | 104th Ave & Landmark Dr |
| 33278 | 104th Ave & Landmark Dr |
| 33281 | Bromley Ln & Medical Center Dr |
| 33282 | Bromley Ln & Medical Center Dr |
| 33288 | Peoria St & Smith Rd |
| 33290 | S Federal Blvd & W Evans Ave Gate E |
| 33296 | US 287 & CO 52 |
| 33297 | US 287 & CO 52 |
| 33298 | S Southlands Pkwy & S Central St |
| 33322 | Smoky Hill Rd & S Gun Club Rd |
| 33323 | Smoky Hill Rd & S Gun Club Rd |
| 33324 | Smoky Hill Rd & S Main St |
| 33325 | Smoky Hill Rd & S Main St |
| 33333 | 5800 Block 88th Ave |
| 33334 | 9400 Block Pecos St |
| 33335 | Pecos St & Cherrywood Dr |
| 33341 | Arapahoe Rd & N 95th St |
| 33342 | Arapahoe Rd & N 95th St |
| 33343 | Lincoln St & 46th Ave |
| 33344 | Lincoln St & 46th Ave |
| 33345 | Peoria St & 33rd Ave |
| 33346 | 33rd Ave & Peoria St |
| 33349 | Broadway & Blake St |
| 33350 | Broadway & Blake St |
| 33355 | Louisiana Ave & S Uravan St |
| 33356 | Louisiana Ave & S Uravan St |
| 33358 | Valley Pkwy & Amaranth Dr |
| 33359 | Eldora Rd & Nederland High School Driveway |
| 33362 | Arapahoe Rd & S Chambers Way |
| 33363 | Arapahoe Rd & S Chambers Way |
| 33364 | Tower Rd & Green Valley Ranch Blvd |
| 33365 | Baseline Rd & Indian Peaks Trail West |
| 33366 | Baseline Rd & Roser Dr |
| 33367 | 7600 Block Hampden Ave |
| 33371 | S Broadway & Floyd Ave |
| 33373 | Park Meadows Pedestrian Bridge |
| 33374 | 30th St & Canyon Blvd |
| 33375 | S Peoria St & Pacific Dr |
| 33376 | S Peoria St & Pacific Dr |
| 33381 | Colorado Blvd & 104th Ave |
| 33383 | Canyon Blvd & 17th St |
| 33384 | 40th Ave & Clayton St |
| 33385 | 11th Ave & Kramer Ct |
| 33387 | Mississippi Ave & S Quebec St |
| 33388 | S Quebec St & S Quebec Way Nearside |
| 33389 | Eppinger Blvd & Grant St |
| 33390 | 4800 Block W Kenyon Ave |
| 33391 | 4800 Block W Kenyon Ave |
| 33402 | Ford St & 12th St |
| 33405 | CO 119 & Big Springs Dr |
| 33406 | CO 119 & W Boulder St |
| 33409 | Arapahoe Ave & Foothills Pkwy Nearside |
| 33410 | 50th Ave & Bridge St |
| 33411 | 50th Ave & Bridge St |
| 33412 | 50th Ave & Mt Massive Dr |
| 33413 | S 50th Ave & Southern St |
| 33415 | W Grant Ranch Blvd & W Dorado Dr W |
| 33419 | 16200 Block Green Valley Ranch Blvd |
| 33420 | 45th Ave & Andes St |
| 33421 | Holly St & 63rd Ave |
| 33422 | Holly St & 63rd Ave |
| 33435 | Himalaya Rd & 50th Ave |
| 33437 | 42nd Ave & Ireland Ct |
| 33438 | Himalaya Rd & 49th Ave |
| 33439 | 42nd Ave & Jericho St |
| 33440 | Himalaya Rd & Green Valley Ranch Blvd |
| 33441 | Green Valley Ranch Blvd & Malaya St |
| 33442 | Himalaya Rd & 49th Ave |
| 33443 | Green Valley Ranch Blvd & Orleans St |
| 33444 | Himalaya Rd & 50th Ave |
| 33445 | Dunkirk St & Dunkirk Way |
| 33448 | Orleans St & 51st Ave |
| 33451 | Orleans St & Stoll St |
| 33452 | Orleans St & 49th Ave |
| 33453 | Green Valley Ranch Blvd & Orleans St |
| 33454 | 42nd Ave & Lisbon St |
| 33455 | 42nd Ave & Jericho St |
| 33456 | 42nd Ave & Ireland St |
| 33460 | Dunkirk St & Dunkirk Way |
| 33461 | Tower Rd & 43rd Ave |
| 33462 | Tower Rd & 43rd Ave |
| 33463 | W 88th Ave & Conifer Rd |
| 33464 | S Revere Pkwy & Arapahoe Rd |
| 33468 | S Ceylon Way & S Ensenada Way |
| 33469 | S Ceylon Way & S Cathay Cir |
| 33471 | Eppinger Blvd & Russell Way |
| 33474 | Huron St & W 88th Ave |
| 33475 | 9500 Block S University Blvd |
| 33476 | S Buckley Rd & Harvard Ave |
| 33477 | S Buckley Rd & Harvard Ave |
| 33480 | CO 93 & CO 128 |
| 33481 | CO 93 & CO 128 |
| 33482 | Dunkirk St & Robins Dr |
| 33484 | 6400 Block South Boulder Rd |
| 33485 | 6400 Block South Boulder Rd |
| 33494 | Colorado Blvd & Summit Grove Pkwy |
| 33495 | W 92nd Ave & Bryant Dr |
| 33496 | 58th Ave & Holly St |
| 33498 | Webster Dr & W 84th Way |
| 33501 | W 88th Ave & Conifer Rd |
| 33502 | Acres Green Dr & Park Meadows Dr |
| 33503 | Acres Green Dr & Park Meadows Dr |
| 33504 | S Buckley Rd & Arizona Dr |
| 33505 | S Buckley Rd & S Pitkin Way |
| 33506 | Yale Ave & S Clermont Dr |
| 33507 | Smoky Hill Rd & Picadilly PnR |
| 33522 | Kipling St & 8th Pl |
| 33527 | US 36 & Broomfield Station Gate C |
| 33528 | US 36 & Broomfield Station Gate D |
| 33529 | US 36 & Broomfield Station Gate E |
| 33533 | US 36 & Broomfield Station Gate H |
| 33534 | US 36 & Broomfield Station Gate J |
| 33535 | US 36 & Broomfield Station Gate K |
| 33536 | US 36 & Broomfield Station Gate L |
| 33539 | Mississippi Ave & S Idalia St |
| 33540 | Mississippi Ave & S Bellaire St |
| 33542 | S Union Blvd & W Cedar Dr |
| 33557 | Downtown Boulder Station Gate K |
| 33558 | Decatur / Federal Station |
| 33559 | Knox Station |
| 33560 | Perry Station |
| 33561 | Sheridan Station |
| 33562 | Lamar Station |
| 33563 | Wadsworth Station |
| 33564 | Garrison Station |
| 33565 | Oak Station |
| 33566 | Federal Center Station |
| 33567 | Red Rocks Community College Station |
| 33568 | Jeffco Government Center Station |
| 33571 | Maxwell Pl & Olmsted Dr |
| 33581 | Sheridan Blvd & W 78th Ave |
| 33583 | Glenarm St & 17th St |
| 33585 | 51st Ave & Tucson Way |
| 33588 | S University Blvd & Easter Ave |
| 33591 | Conifer Rd & W 80th Ave |
| 33592 | Conifer Rd & W 80th Ave |
| 33594 | 36th Ave & Quebec St |
| 33597 | Central Park Blvd & 35th Ave |
| 33598 | Central Park Blvd & 35th Ave |
| 33601 | Syracuse St & 36th Ave |
| 33604 | Broadway & Hawthorn Ave |
| 33606 | Syracuse St & 32nd Ave |
| 33607 | Syracuse St & 32nd Ave |
| 33608 | 36th Ave & Syracuse St |
| 33609 | 36th Ave & Syracuse St |
| 33611 | Green Valley Ranch Blvd & Memphis St |
| 33612 | 5000 Block S Picadilly St |
| 33614 | Fitzsimons Pkwy & Montview Blvd |
| 33620 | 1800 Block 30th St |
| 33628 | Adams County Pkwy & Valente Dr |
| 33629 | Adams County Pkwy & Valente Dr |
| 33630 | 120th Ave & US 85 |
| 33631 | 120th Ave & US 85 |
| 33632 | MLK Blvd & Monaco Pkwy |
| 33633 | 120th Ave & Moline St |
| 33634 | 120th Ave & Peoria St |
| 33635 | 120th Ave & Peoria St |
| 33636 | 120th Ave & Moline St |
| 33637 | 9300 Block Grant St |
| 33638 | 9300 Block Grant St |
| 33640 | Quebec St & MLK Blvd |
| 33641 | Washington St & 78th Pl |
| 33642 | W 20th Ave & Pierce St |
| 33643 | W 20th Ave & Pierce St |
| 33644 | 104th Ave & Sable Blvd |
| 33645 | 104th Ave & Sable Blvd |
| 33651 | Federal Center Station Gate D |
| 33652 | Federal Center Station Gate E |
| 33655 | Federal Center Station Gate H |
| 33656 | Federal Center Station Gate J |
| 33659 | Federal Center Station Gate M |
| 33660 | Federal Center Station Gate N |
| 33661 | Federal Center Station Gate P |
| 33665 | Union Blvd & W 4th Ave |
| 33666 | Wadsworth Blvd & W 9th Ave |
| 33667 | Wadsworth Blvd & W 9th Ave |
| 33678 | S Peoria St & Exposition Ave |
| 33679 | S Peoria St & Ohio Ave |
| 33680 | Peoria St & 23rd Ave |
| 33683 | US 287 & Isabelle Rd |
| 33685 | US 287 & Isabelle Rd |
| 33686 | I-25 / Broadway Station |
| 33692 | Decatur / Federal Station Gate B |
| 33693 | Decatur / Federal Station Gate C |
| 33694 | Decatur / Federal Station Gate D |
| 33698 | Jay Rd & Lonetree Ct |
| 33699 | Jay Rd & Lonetree Ct |
| 33700 | Downtown Boulder Station |
| 33701 | Civic Center Station |
| 33703 | 30th / Downing Station |
| 33704 | Alameda Station |
| 33705 | Arapahoe at Village Center Station |
| 33706 | Belleview Station |
| 33707 | Broadway Marketplace |
| 33708 | Colorado Station |
| 33709 | County Line Station |
| 33710 | Dayton Station |
| 33711 | Dry Creek Station |
| 33712 | Englewood Station |
| 33713 | Evans Station |
| 33714 | Lincoln Station |
| 33715 | Littleton / Downtown Station |
| 33716 | Littleton / Mineral Station |
| 33719 | Nine Mile Station |
| 33720 | Orchard Station |
| 33721 | Southmoor Station |
| 33722 | University of Denver Station |
| 33723 | Yale Station |
| 33724 | Colfax at Auraria Station |
| 33725 | Louisiana / Pearl Station |
| 33726 | Oxford-City of Sheridan Station |
| 33727 | Union Station |
| 33732 | Thornton East Side |
| 33733 | Thornton West Side |
| 33734 | US 36 / Sheridan Station East Side |
| 33735 | US 36 / Sheridan Station West Side |
| 33736 | US 36 / Church Ranch Station West Side |
| 33737 | US 36 / Church Ranch Station East Side |
| 33738 | US 36 & McCaslin Station Gate C |
| 33739 | US 36 / McCaslin Station East Side |
| 33740 | 40th  / Airport - Gateway Park Station |
| 33741 | Federal Center Station |
| 33743 | Table Mesa |
| 33744 | US 36 / Flatiron Station East Side |
| 33745 | US 36 / Broomfield Station |
| 33746 | Wagon Road |
| 33749 | Arapahoe Rd & East Boulder Trail |
| 33750 | Arapahoe Rd & East Boulder Trail |
| 33753 | Kimbark St & 4th Ave |
| 33754 | Kimbark St & 6th Ave |
| 33786 | 104th Ave / Revere |
| 33788 | 39th St / Table Mesa |
| 33789 | 27th Way / Broadway |
| 33790 | Alameda / Havana |
| 33791 | Boulder Church of The Nazarene |
| 33792 | Bergen Park |
| 33793 | Aspen Park |
| 33803 | 104th Ave & Walden St |
| 33804 | 104th Ave & Walden St |
| 33805 | S Chambers Rd & Haseley Dr |
| 33806 | S Chambers Rd & Haseley Dr |
| 33807 | C470 / University Blvd |
| 33809 | Evergreen |
| 33810 | Genesee Park |
| 33811 | Highlands Ranch Town Center |
| 33816 | Hwy 119 / Niwot |
| 33817 | Ken Caryl / C-470 |
| 33818 | Lafayette |
| 33819 | Lincoln / Jordan |
| 33820 | Longmont |
| 33821 | Public Rd & Exempla Cir |
| 33822 | Public Rd & Exempla Cir |
| 33832 | Nederland |
| 33833 | Olde Town Arvada |
| 33834 | Olympic Park |
| 33835 | Paradise Hills |
| 33836 | Parker |
| 33837 | Pine Junction |
| 33838 | Pinery |
| 33839 | Hale Pkwy & Dahlia St |
| 33840 | 8th / Coffman |
| 33841 | Sh 72 / Sh 93 |
| 33842 | Smoky Hill / Picadilly |
| 33843 | Southwest Plaza |
| 33844 | Tantra Dr / Table Mesa |
| 33845 | US 285 / Twin Forks |
| 33846 | US 285 / Mountain View |
| 33847 | US 287 / 21st Ave |
| 33848 | US 287 / Niwot Rd |
| 33850 | US 85 / Bridge St |
| 33851 | Wadsworth / Hampden |
| 33853 | South Boulder Rd & Cottonwood Dr |
| 33855 | US 36 & Table Mesa Station Gate B |
| 33870 | 700 Block W 104th Ave |
| 33874 | 55th St & Blackhawk Rd |
| 33875 | Tenino Ave & Oneida St |
| 33876 | Tenino Ave & Manhattan Dr |
| 33877 | 19600 Block Smoky Hill Rd |
| 33878 | 19600 Block Smoky Hill Rd |
| 33914 | Nelson Rd & Gooseberry Dr |
| 33915 | Nelson Rd & Gooseberry Dr |
| 33929 | Uptown Ave & Destination Dr |
| 33930 | Uptown Ave & Destination Dr |
| 33940 | S Lewiston Way & Mccallin Gate |
| 33941 | Knox Station |
| 33942 | W 88th Ave & Teller St |
| 33948 | Jeffco Government Center Station |
| 33951 | Knox Ct & W 12th Ave |
| 33952 | Knox Ct & W 12th Ave |
| 33953 | Lamar St & W 13th Ave |
| 33954 | Lamar St & W 13th Ave |
| 33955 | Federal Center Station |
| 33957 | Garrison Station |
| 33958 | Decatur / Federal Station |
| 33959 | Lamar Station |
| 33960 | Oak Station |
| 33962 | Oak Station Gate B |
| 33963 | Oak Station Gate C |
| 33964 | Oak Station Gate D |
| 33965 | Perry Station |
| 33966 | Red Rocks Community College Station |
| 33967 | Sheridan Station |
| 33968 | Sheridan Station |
| 33969 | Sheridan Station |
| 33970 | Wadsworth Station |
| 33971 | Wadsworth Blvd & W 13th Ave |
| 33972 | Decatur / Federal Station Gate A |
| 33975 | Sheridan Blvd & W 76th Ave |
| 33988 | S Tamarac Pkwy & Quincy Ave |
| 33989 | W Colfax Ave & Tremont Pl |
| 33991 | S Havana St & Alameda Ave Farside |
| 33992 | Alameda Ave & S Havana St |
| 33996 | Tower Rd & Colfax Ave |
| 33997 | Colfax Ave & Tower Rd |
| 34003 | Nine Mile Station |
| 34004 | Dayton Station |
| 34005 | Lincoln Station |
| 34006 | County Line Station |
| 34007 | Dry Creek Station |
| 34008 | Arapahoe at Village Center Station |
| 34009 | Orchard Station |
| 34010 | Belleview Station |
| 34011 | Southmoor Station |
| 34012 | Yale Station |
| 34013 | Colorado Station |
| 34014 | University of Denver Station |
| 34015 | Louisiana & Pearl Station |
| 34102 | 120th Ave & Prairie View High School |
| 34103 | National Renewable Energy Lab |
| 34109 | 10th / Osage Station |
| 34110 | Ball Arena / Elitch Gardens Station |
| 34111 | Empower Field at Mile High |
| 34112 | Auraria West Campus Station |
| 34113 | Theatre District / Convention Center |
| 34114 | 16th Street / California Station |
| 34115 | 16th Street / Stout Station |
| 34116 | 18th St / California Station |
| 34117 | 18th St / Stout Station |
| 34118 | 20th St / Welton Station |
| 34119 | 25th St / Welton Station |
| 34120 | 27th St / Welton Station |
| 34125 | McCaslin Blvd & Cherrywood Ln |
| 34128 | McCaslin Blvd & W Cherry St |
| 34129 | 106th / Melody |
| 34133 | Coalton Rd & Rock Creek Pkwy |
| 34134 | Bear Valley |
| 34136 | Cherry Creek |
| 34137 | Colfax / Federal |
| 34140 | Federal / Evans |
| 34142 | Golden |
| 34144 | Lakewood Commons |
| 34145 | Race / Davies |
| 34147 | Ulster / Tufts |
| 34150 | 1150 Block Prairie Center Pkwy |
| 34154 | S Abilene St & Cedar Ave |
| 34155 | S Abilene St & Cedar Ave |
| 34166 | Lashley St & E 3rd Ave |
| 34167 | S Monaco Pkwy & Hampden Ave |
| 34170 | Hover St & 18th Ave |
| 34171 | Hover St & Wedgewood Ave |
| 34172 | Lashley St & E 5th Ave |
| 34173 | Lashley St & E 5th Ave |
| 34174 | Lashley St & E Longs Peak Ave |
| 34175 | Lashley St & E Longs Peak Ave |
| 34176 | 21st Ave & Emery St |
| 34177 | 21st Ave & Emery St |
| 34179 | 9th Ave & Bross St |
| 34180 | 9th Ave & Pratt St |
| 34183 | Kansas Ave & S Sherman St |
| 34184 | Kansas Ave & S Sherman St |
| 34185 | S Sherman St & Iowa St |
| 34186 | S Sherman St & Iowa St |
| 34187 | Grand Ave & S Lincoln St |
| 34188 | Grand Ave & S Bowen St |
| 34189 | S Sunset St & Lefthand Cir |
| 34190 | S Hover St & Ken Pratt Blvd |
| 34191 | S Hover St & Ken Pratt Blvd |
| 34195 | US 36 & Table Mesa Station Gate A |
| 34196 | 16th Ave & Quentin St |
| 34200 | W 17th Ave & Sheridan Blvd |
| 34201 | W Colgate Pl & S Sheridan Blvd |
| 34213 | Clover Basin Dr & Larkspur Dr |
| 34214 | E 9th Ave & Kimbark St |
| 34215 | 3rd Ave & Kimbark St |
| 34233 | Knox Station |
| 34234 | Perry Station |
| 34235 | Sheridan Station |
| 34236 | Lamar Station |
| 34237 | Lakewood-Wadsworth Station |
| 34238 | Garrison Station |
| 34239 | Oak Station |
| 34240 | Red Rocks College Station |
| 34241 | Jefferson CO Government-Golden Station |
| 34242 | S Sunset St & Pike Rd |
| 34251 | 60th / Dahlia |
| 34258 | Nelson Rd & Airport Rd |
| 34259 | US 36 / Flatiron Station West Side |
| 34263 | W 1st Ave & Sheridan Blvd |
| 34265 | W Holden Pl & Federal Blvd |
| 34274 | W Florida Ave & S Federal Blvd |
| 34276 | Highlands Ranch Pkwy & Wildcat Reserve Pkwy |
| 34312 | Union Station Gate B17 |
| 34313 | Union Station Gate B15 |
| 34314 | Union Station Gate B16 |
| 34315 | Union Station Gate B18 |
| 34324 | Union Station Gate B5 |
| 34325 | Union Station Gate B6 |
| 34326 | Union Station Gate B7 |
| 34327 | Union Station Gate B8 |
| 34328 | Union Station Gate B9 |
| 34329 | Union Station Gate B10 |
| 34333 | W 46th Ave & Tejon St |
| 34334 | W 46th Ave & Tejon St |
| 34335 | 20th St & Pearl St |
| 34336 | South Boulder Rd & Angevine Way |
| 34337 | Pine Junction PnR |
| 34342 | Huron St & Community Center Dr |
| 34345 | Zuni St & W 50th Ave |
| 34346 | W 50th Ave & Zuni St |
| 34347 | Zuni St & W 47th Ave |
| 34348 | Zuni St & W Elk Pl |
| 34349 | W 46th Ave & Zuni St |
| 34350 | W 46th Ave & Zuni St |
| 34355 | Quail St & W Colfax Ave |
| 34357 | Sheridan Blvd & W 20th Ave |
| 34361 | Tower Rd & 28th Ave |
| 34362 | Tower Rd & 28th Ave |
| 34366 | 72nd Ave & Fairfax Dr |
| 34368 | Hampden Ave & S Emerson St |
| 34370 | W 2nd Pl & Union Blvd |
| 34382 | Bent Way & Hover Rd |
| 34384 | Wewatta St & 17th St |
| 34389 | Prairie Center Pkwy & S 27th Ave |
| 34390 | Diamond Cir & Aspen Ridge Dr |
| 34391 | Aspen Ridge Dr & Diamond Cir |
| 34393 | S Santa Fe Dr & Blakeland Dr |
| 34394 | S Santa Fe Dr & Blakeland Dr |
| 34399 | 40th Ave & Central Park Blvd |
| 34400 | 40th Ave & Central Park Blvd |
| 34401 | 40th Ave & Havana St |
| 34403 | Quebec St & 28th Ave |
| 34405 | Prairie Ctr Pkwy & Medical Ctr Dr |
| 34408 | Prairie Center Pkwy & 2300 South |
| 34409 | Prairie Center Pkwy & 2300 South |
| 34410 | Prairie Center Pkwy & 2100 South |
| 34411 | Prairie Center Pkwy & 2100 South |
| 34413 | 1150 Block Prairie Center Pkwy |
| 34414 | Bromley Ln & Tower Rd |
| 34415 | Diamond Cir & Black Diamond Dr |
| 34416 | Aspen Ridge Dr & Black Diamond Dr |
| 34417 | Aspen Ridge Dr & Black Diamond Dr |
| 34421 | Holly St & 60th Ave |
| 34428 | Walnut St & 40th Ave |
| 34430 | S Parker Rd & Warren Ave |
| 34432 | So Chambers Rd & Aventerra Pkwy |
| 34433 | South Chambers Rd & Aventerra Pkwy |
| 34434 | 46th Ave & Quivas St |
| 34435 | 46th Ave & Quivas St |
| 34440 | South Federal Blvd & West Alameda Ave |
| 34442 | MLK Blvd & Niagara St |
| 34443 | Prairie Center Pkwy Loop |
| 34444 | W Coal Mine Ave & S Kipling St |
| 34449 | Boulder Junction at Depot Square Station Gate B3 |
| 34451 | Boulder Junction at Depot Square Station Gate B5 |
| 34454 | Boulder Junction at Depot Square Station |
| 34459 | Morrison Rd & S Meade St |
| 34460 | Morrison Rd & W Nevada Pl |
| 34461 | Morrison Rd & W Nevada Pl |
| 34462 | Morrison Rd & W Nevada Pl |
| 34463 | W Evans Ave & S Sheridan Blvd |
| 34464 | Morrison Rd & W Ada Pl |
| 34465 | 38th & Blake Station Track 1 |
| 34466 | 38th & Blake Station Track 2 |
| 34467 | 40th & Colorado Station Track 1 |
| 34468 | 40th & Colorado Station Track 2 |
| 34469 | Central Park Station Track 1 |
| 34470 | Central Park Station Track 2 |
| 34471 | Peoria Station Track 1 |
| 34472 | Peoria Station Track 2 |
| 34473 | 40th Ave & Airport Blvd - Gateway Park Station Track 1 |
| 34474 | 40th Ave & Airport Blvd - Gateway Park Station Track 2 |
| 34477 | 40th & Colorado Station Gate A |
| 34478 | 40th & Colorado Station Gate B |
| 34479 | 40th & Colorado Station Gate C |
| 34480 | 40th & Colorado Station Gate D |
| 34481 | 40th & Colorado Station Gate E |
| 34483 | Central Park Station Gate A2 |
| 34484 | Central Park Station Gate A3 |
| 34485 | Central Park Station Gate B1 |
| 34486 | Central Park Station Gate B2 |
| 34488 | Central Park Station Gate C1 |
| 34489 | Central Park Station Gate C2 |
| 34490 | Central Park Station Gate C3 |
| 34491 | Central Park Station Gate D1 |
| 34492 | Central Park Station Gate D2 |
| 34493 | Central Park Station Gate D3 |
| 34495 | Peoria Station Gate B |
| 34496 | Peoria Station Gate C |
| 34497 | Peoria Station Gate D |
| 34499 | Peoria Station Gate F |
| 34500 | 40th / Colorado Station |
| 34501 | Central Park Station |
| 34502 | Peoria Station |
| 34503 | Denver Airport Station |
| 34504 | Wheat Ridge / Ward Road Station |
| 34505 | Arvada Ridge Station |
| 34506 | 60th / Sheridan - Arvada Gold Strike Station |
| 34507 | Clear Creek / Federal Station |
| 34508 | Pecos Junction Station |
| 34509 | Downing St & 29th Ave |
| 34510 | Wheat Ridge - Ward Station Track 1 |
| 34515 | Wheat Ridge-Ward Station Gate E |
| 34519 | Arvada Ridge Station Track 2 |
| 34520 | Arvada Ridge Station Track 1 |
| 34523 | Arvada Ridge Station Gate C |
| 34524 | Arvada Ridge Station Gate D |
| 34525 | 60th & Sheridan - Arvada Gold Strike Station Track 2 |
| 34526 | 60th & Sheridan - Arvada Gold Strike Station Track 1 |
| 34527 | 60th & Sheridan-Arvada Gold Strike Station Gate A |
| 34528 | 60th & Sheridan-Arvada Gold Strike Station Gate B |
| 34529 | Clear Creek - Federal Station Track 2 |
| 34530 | Clear Creek - Federal Station Track 1 |
| 34531 | Clear Creek-Federal Station Gate A |
| 34532 | Clear Creek-Federal Station Gate B |
| 34534 | Olde Town Arvada Stn Gate A |
| 34535 | Olde Town Arvada Stn Gate B |
| 34536 | Olde Town Arvada Stn Gate C |
| 34537 | Olde Town Arvada Stn Gate D |
| 34538 | Olde Town Arvada Stn Gate E |
| 34539 | Olde Town Arvada Stn Gate F |
| 34540 | Olde Town Arvada Stn Gate G |
| 34541 | Olde Town Arvada E-Bound |
| 34542 | Olde Town Arvada W-Bound |
| 34543 | Pecos Junction Station Track 2 |
| 34544 | Pecos Junction Station Track 1 |
| 34546 | Pecos Junction Station Gate B |
| 34548 | 41st / Fox Station |
| 34549 | Westminster Station |
| 34558 | 41st & Fox Station Track 1 |
| 34559 | 41st & Fox Station Track 2 |
| 34560 | Westminster Station S-Bound |
| 34561 | Westminster Station N-Bound |
| 34562 | W Colfax Ave & Oak St |
| 34564 | Evergreen PnR  {1302} |
| 34565 | W Oxford Ave & S Navajo St |
| 34566 | S Kalamath St & W Oxford Ave |
| 34570 | Washington St & 58th Ave |
| 34574 | Iliff Station |
| 34575 | Iliff Station |
| 34577 | Florida Station |
| 34578 | Florida Station |
| 34579 | Aurora Metro Center Station |
| 34580 | Aurora Metro Center Station |
| 34581 | 2nd & Abilene Station |
| 34582 | 2nd & Abilene Station |
| 34583 | 13th Ave Station |
| 34584 | 13th Ave Station |
| 34585 | Colfax Station |
| 34586 | Colfax Station |
| 34587 | Fitzsimons Station |
| 34588 | Fitzsimons Station |
| 34589 | 21st Ave & Terry St  {1st Pass} |
| 34596 | 72nd Ave & Colorado Blvd |
| 34605 | 61st & Pena Station Track 1 |
| 34606 | 61st & Pena Station Track 2 |
| 34607 | 28th St & Arapahoe Ave |
| 34608 | S Monroe St & Evans Ave |
| 34609 | S Monroe St & Evans Ave |
| 34611 | Buchtel Blvd & S Monroe St |
| 34612 | W 14th Ave & Vance St |
| 34613 | W 14th Ave & Reed St |
| 34614 | Decatur St & W Holden Pl |
| 34645 | Broadway & 70th Ave |
| 34646 | Broadway & 70th Ave |
| 34655 | US 36 & McCaslin Station Gate B |
| 34656 | US 36 & McCaslin Station Gate E |
| 34657 | US 36 & Flatiron Station Gate A |
| 34665 | Hover St & Village at The Peaks Mall |
| 34666 | Hover St & Village at The Peaks Mall |
| 34667 | Union Station Track 1 |
| 34668 | Union Station Track 2 |
| 34670 | Smith Rd & Syracuse St. |
| 34671 | 7800 Block Smith Rd |
| 34672 | S Bannock St & W Dakota Ave |
| 34673 | 2100 Block 95th Ave |
| 34674 | Huron St & W 106th Ave |
| 34675 | W 26th Ave & Federal Blvd |
| 34676 | W 26th Ave & Federal Blvd |
| 34677 | Iliff Station |
| 34678 | Aurora Metro Center Station |
| 34679 | Florida Station |
| 34680 | 2nd Ave & Abilene Station |
| 34681 | 13th Ave Station |
| 34682 | Colfax Station |
| 34683 | Fitzsimons Station |
| 34684 | 38th / Blake Station |
| 34685 | 61st / Pena Station |
| 34689 | W Mississippi Ave & S Eliot St |
| 34690 | W Mississippi Ave & S Cherokee St |
| 34701 | Westminster Station Gate B |
| 34702 | Westminster Station Gate C |
| 34703 | Westminster Station Gate D |
| 34706 | US 36 / McCaslin Station West Side |
| 34707 | 31st Ave & Downing St |
| 34713 | Maxwell Pl & Orleans St |
| 34714 | Orleans St & Maxwell Pl |
| 34715 | Albrook Dr & Peoria St |
| 34716 | 2nd Ave & Abilene St |
| 34717 | W 26th Ave & Lowell Blvd |
| 34718 | W 26th Ave & Irving St |
| 34719 | W 26th Ave & Irving St |
| 34723 | W 26th Ave & Clay St |
| 34724 | S Colorado Blvd & Evans Ave |
| 34726 | Alameda Ave & S Ironton St |
| 34727 | Mississippi Ave & S Dahlia St |
| 34728 | Mississippi Ave & S Cherry St |
| 34729 | Mississippi Ave & S Dahlia St |
| 34730 | 5100 Block Mississippi Ave |
| 34731 | S Blackhawk St & Mississippi Ave |
| 34732 | S Blackhawk St & Mississippi Ave |
| 34733 | S Blackhawk St & Kentucky Pl |
| 34734 | 800 Block S Blackhawk St |
| 34735 | S Blackhawk St & Exposition Ave |
| 34737 | Alameda Ave & S Jamaica Way |
| 34738 | Peoria Station Gate G |
| 34739 | Peoria Station Gate H |
| 34742 | S Public Rd & Old Laramie Trail |
| 34743 | S Public Rd & Old Laramie Trail |
| 34744 | Peoria Station |
| 34745 | Peoria Station |
| 34759 | Dransfeldt Rd & Mainstreet |
| 34760 | Dransfeldt Rd & Plaza Dr |
| 34781 | Union Station Track 7 |
| 34782 | Union Station Track 8 |
| 34783 | Via Varra Rd & Midway Blvd |
| 34784 | Via Varra Rd & Midway Blvd |
| 34787 | 38th St & Wynkoop St |
| 34788 | Central Park Blvd & 54th Ave |
| 34793 | 60th Ave & Monaco St |
| 34796 | Ireland St & 55th Ave |
| 34798 | Ireland St & Maxwell Pl |
| 34799 | Maxwell Pl & Ireland St |
| 34800 | Maxwell Pl & 55th Ave |
| 34801 | Maxwell Pl & Jebel Ct |
| 34802 | Maxwell Pl & Kirk St |
| 34803 | Maxwell Pl & Kirk St |
| 34804 | Maxwell Pl & Malaya St |
| 34805 | Maxwell Pl & Malaya St |
| 34806 | Maxwell Pl & Netherland St |
| 34807 | Maxwell Pl & Netherland St |
| 34808 | Orleans St & 53rd Pl |
| 34809 | Orleans St & 53rd Pl |
| 34810 | Orleans St & 52nd Ave |
| 34811 | Orleans St & 52nd Ave |
| 34812 | Orleans St & 51st Dr |
| 34813 | Orleans St & 51st Dr |
| 34814 | Orleans St & 51st Ave |
| 34815 | Orleans St & Stoll Pl |
| 34816 | Orleans St & 49th Ave |
| 34847 | Canterbury Dr & Willoughby Blvd |
| 34850 | Orleans St & Green Valley Ranch Blvd |
| 34852 | Himalaya Rd & Mitchell Pl |
| 34853 | Himalaya Rd & Mitchell Pl |
| 34854 | Himalaya Rd & 46th Ave |
| 34855 | Himalaya Rd & 46th Ave |
| 34856 | 47th Ave & Himalaya Rd |
| 34857 | 47th Ave & Gibraltar St |
| 34858 | Albrook Dr & Peoria St |
| 34859 | Andrews Dr & Titan Ct |
| 34860 | Andrews Dr and Worchester St |
| 34861 | Andrews Dr & Elgin Pl |
| 34862 | Andrews Dr & Billings St |
| 34863 | Andrews Dr & Elk Pl |
| 34864 | Andrews Dr & Crown Blvd |
| 34865 | Crown Blvd & 50th Ave |
| 34866 | Crown Blvd & 50th Ave |
| 34867 | 51st Ave & Chandler Way |
| 34868 | 51st Ave & Chandler Way |
| 34869 | 51st Ave & Columbus Way |
| 34870 | 51st Ave & Boiling Dr |
| 34871 | 51st Ave & Dillon St |
| 34872 | 51st Ave & Crystal Way |
| 34873 | 51st Ave & Deephaven Ct |
| 34874 | 51st Ave & Deephaven Ct |
| 34875 | 33rd Ave & Peoria St |
| 34876 | Green Valley Ranch Blvd & Tower Rd |
| 34877 | Green Valley Ranch Blvd & Tower Rd |
| 34878 | Green Valley Ranch Blvd & Argonne St |
| 34879 | Green Valley Ranch Blvd & Argonne St |
| 34880 | Green Valley Ranch Blvd & Flanders Way |
| 34887 | 30th Ave & Peoria St |
| 34888 | Holly St & Smith Rd |
| 34889 | Holly St & 39th Ave |
| 34890 | Holly St & 39th Ave |
| 34891 | S Parker Rd & Quincy Ave |
| 34892 | 4100 Block S Parker Road |
| 34894 | Hampden Ave & S Biscay St |
| 34895 | Hampden Ave & S Biscay St |
| 34896 | 32nd Ave & Chambers Rd |
| 34898 | Gateway Ave & Eagle Ct |
| 34899 | Gateway Ave & Eagle St |
| 34900 | Gateway Ave & Enid Way |
| 34901 | Gateway Ave & Enid Way |
| 34902 | Gateway Ave & Fraser Way |
| 34903 | Gateway Ave & Fraser Way |
| 34916 | 6100 Block Arapahoe Ave |
| 34917 | Highlands Ranch Pkwy & Fairview Pkwy |
| 34918 | Highlands Ranch Pkwy & Viaggio Way |
| 34921 | 56th Ave & Genoa St |
| 34922 | Peoria St & 49th Ave |
| 34925 | Kipling Ct & W 51st Pl |
| 34926 | Kipling Ct & W 52nd Pl |
| 34943 | W 52nd Ave & Carr St |
| 34946 | W 52nd Ave & Allison St |
| 34947 | Allison St & 5300 Block |
| 34948 | Allison St & 5300 Block |
| 34949 | W 55th Ave & Zephyr Ct |
| 34950 | W 55th Ave & Zephyr Ct |
| 34952 | W 55th Ave & Olde Wadsworth Blvd |
| 34954 | Carr St & W 53rd Ave |
| 34955 | Carr St & Brentwood St |
| 34959 | W 57th Ave & Cody St |
| 34960 | W 57th Ave & Glen Ellen Dr |
| 34964 | W 57th Ave & Estes St |
| 34965 | W 57th Ave & Everett St |
| 34966 | W 57th Ave & Garrison St |
| 34967 | W 57th Ave & Garrison St |
| 34969 | W 57th Ave & W 56th Pl |
| 34970 | 11th St & Auraria Pkwy |
| 34971 | W 56th Ave & Wadsworth Bypass |
| 34972 | W 56th Ave & Wadsworth Bypass |
| 34973 | W 56th Ave & Newland Way |
| 34974 | W 56th Ave & Newland Way |
| 34975 | Central Park Blvd & 46th Pl |
| 34976 | Central Park Blvd & 46th Pl |
| 34977 | Central Park Blvd & Northfield Blvd |
| 34978 | Grandview Meadows Dr & Nelson Rd |
| 34979 | S Collyer St & Quebec St |
| 34983 | S Parker Rd & Temple Dr |
| 34984 | S Parker Rd & Temple Dr |
| 34985 | S Parker Rd & Belleview Ave |
| 34986 | S Parker Rd & Belleview Ave |
| 34989 | S Parker Rd & Whitaker Pl |
| 34990 | S Parker Rd & Whitaker Pl |
| 34991 | S Main St & W Bromley Ln |
| 35002 | Peck Dr & Redmond Dr |
| 35011 | Alameda Station Gate E |
| 35012 | Alameda Station Gate F |
| 35014 | Colfax Station |
| 35024 | W Virginia Ave & S Upham St |
| 35030 | Civic Center Station (16th Drop-Off |
| 35032 | Civic Center Station Gate 2 |
| 35033 | Civic Center Station Gate 3 |
| 35034 | Civic Center Station Gate 4 |
| 35035 | Civic Center Station Gate 5 |
| 35036 | Civic Center Station Gate 6 |
| 35038 | Civic Center Station Gate 8 |
| 35043 | Monaco St & 70th Pl |
| 35044 | 33rd Pl & Fraser St |
| 35045 | 33rd Pl & Fraser St |
| 35046 | 33rd Pl & Sable Blvd |
| 35047 | 33rd Pl & Sable Blvd |
| 35049 | Arapahoe Ave & 14th St |
| 35052 | W 26th Ave & Sheridan Blvd |
| 35101 | Clover Basin Dr & Airport Rd |
| 35102 | Salida Ct & Walden St |
| 35103 | 19th Ave & Grant St |
| 35104 | 19th Ave & Pearl St |
| 35108 | Uptown Ave & Broomfield Ln |
| 35109 | Uptown Ave & Broomfield Ln |
| 35114 | 26th Ave & Yates St |
| 35181 | 5400 Block W 72nd Ave |
| 35182 | Tower Rd & 61st Ave |
| 35183 | Tower Rd & 61st Ave |
| 35197 | Brighton Blvd & 33rd St |
| 35198 | Brighton Blvd & 33rd St |
| 35199 | Gunpark Dr & Lookout Rd |
| 35200 | Ward Rd & I-70 Frontage Rd |
| 35201 | 4700 Block Ward Rd |
| 35202 | Kipling Pkwy & W 55th Ave |
| 35203 | Kipling Pkwy & W 55th Ave |
| 35204 | Sky Ridge Station |
| 35205 | Sky Ridge Station |
| 35207 | Lone Tree City Center Station |
| 35209 | Lone Tree City Center Station |
| 35211 | Ridgegate Parkway Station |
| 35212 | Ridgegate Parkway Station |
| 35215 | 28th St & Canyon Blvd |
| 35216 | 19th St & Lawrence St |
| 35227 | W Ithaca Ave & S Fox St |
| 35228 | W Ithaca Ave & S Fox St |
| 35229 | Larimer St & 26th St |
| 35230 | Larimer St & 28th St |
| 35231 | Larimer St & 30th St |
| 35232 | Larimer St & 32nd St |
| 35233 | Larimer St & 34th St |
| 35234 | Larimer St & Downing St |
| 35242 | US 36 & Flatiron Station Gate F |
| 35243 | Sky Ridge Station |
| 35244 | Lone Tree City Center Station |
| 35245 | Ridgegate Parkway Station |
| 35246 | 48th & Brighton-National Western Station Track 1 |
| 35247 | 48th & Brighton-National Western Station Track 1 |
| 35248 | Commerce City - 72nd Station Track 1 |
| 35249 | Commerce City - 72nd Station Track 2 |
| 35250 | Original Thornton - 88th Station Track 1 |
| 35251 | Original Thornton - 88th Station Track 2 |
| 35252 | Thornton Crossroads - 104th Station Track 1 |
| 35253 | Thornton Crossroads - 104th Station Track 2 |
| 35254 | Northglenn - 112th Station Track 1 |
| 35255 | Northglenn - 112th Station Track 2 |
| 35257 | Eastlake - 124th Station Track 2 |
| 35266 | 16th & Stout Station |
| 35272 | 7400 Block W Long Dr |
| 35273 | 48th Ave & Race St |
| 35275 | 12200 Block Claude Ct |
| 35276 | 12200 Block Claude Ct |
| 35277 | Community Center Dr & 112th Ave |
| 35278 | Community Center Dr & 112th Ave |
| 35279 | 112th Ave & Irma Dr |
| 35280 | 112th Ave & Irma Dr |
| 35281 | 128th Ave & Bellaire St |
| 35282 | 128th Ave & Bellaire St |
| 35283 | 128th Ave & Eudora Dr |
| 35284 | 128th Ave & Summit Grove Pkwy |
| 35285 | 128th Ave & Holly St |
| 35286 | Holly St & 128th Ave |
| 35294 | Colorado Blvd & 136th Ave |
| 35295 | Colorado Blvd & 133rd Ave |
| 35298 | Holly St & Holly Cir |
| 35299 | Holly St & Holly Cir |
| 35320 | 38th & Blake Station |
| 35321 | Colfax Ave & Steele St |
| 35355 | S University Blvd & Harvard Ave |
| 35356 | Youngfield St & W 38th Ave |
| 35358 | S Lewiston Way & Mccallin Gate |
| 35359 | S Lewiston Way & S Jasper Way |
| 35360 | Courtesy Rd & Hecla Dr |
| 35362 | 48th Ave/Brighton Blvd @ Nat`L Western Ctr |
| 35363 | Commerce City / 72nd Ave Station |
| 35364 | Original Thornton / 88th Ave Station |
| 35365 | Thornton Crossroads / 104th Ave Station |
| 35366 | Northglenn / 112th Ave Station |
| 35367 | Eastlake /124th Ave |
| 35368 | Colfax Ave & Steele St |
| 35369 | Colfax Ave & Uinta St |
| 35370 | Colfax Ave & Uinta St |
| 35372 | Brighton Blvd & 47th Ave |
| 35373 | Brighton Blvd & 47th Ave |
| 35374 | Pecos St and I-76 |
| 35375 | Pecos St and I-76 |
| 35379 | W 38th Ave & Youngfield St |
| 35383 | I-25 & Broadway Station |
| 35392 | W 55th Ave & Vance St |
| 35398 | 30th St & Pearl St |
| 35400 | Stout St & 18th St |
| 35404 | Bromley Ln & Judicial Center Dr |
| 35406 | Main St & Gateway Dr |
| 35407 | CO 42 & Hecla Dr |
| 35408 | CO 42 & Baseline Rd |
| 35409 | CO 42 & Baseline Rd |
| 35410 | Forest Park & Arapahoe Rd |
| 35411 | Northpark Dr & 95th St |
| 35428 | W Alameda Ave & S Bannock St |
| 35438 | S Boulder Rd & Garfield Ave |
| 35474 | Larimer St & 12th St |
| 35475 | US 287 & Medtronic Dr |
| 35479 | Ford St & 15th St |
| 35480 | South Golden Rd & Utah St |
| 35482 | 13600 Block Via Varra |
| 35483 | 13500 Block Via Varra |
| 35488 | Lutheran Hospital Wheat Ridge |
| 35494 | Merlin Dr & E Spaulding St |
| 35495 | Merlin Dr & E Spaulding St |
| 35496 | S 120th St & Canterbury Dr |
| 35498 | South Boulder Rd & Round Table Dr |
| 35499 | South Boulder Rd & Round Table Dr |
| 35500 | Baseline Rd & Finch Ave |
| 35501 | Baseline Rd & Finch Ave |
| 35502 | Baseline Rd & Burlington Ave |
| 35503 | Baseline Rd & Burlington Ave |
| 35504 | Emma St & 120th St |
| 35506 | 2700 Block Dagney Way |
| 35509 | 104th Ave & Joliet St |
| 35510 | 104th Ave & Joliet St |
| 35511 | Colfax & Williams Temp Stop |
| 35512 | Colfax Ave & Lafayette St |
| 35513 | Colfax Ave & Lafayette St |
| 35514 | Colfax Ave & Ogden St |
| 35515 | Colfax Ave & Emerson St |
| 35516 | Colfax Ave & Washington St |
| 35517 | Colfax Ave & Washington St |
| 35518 | Downtown Boulder Station Gate M |
| 35519 | Downtown Boulder Station Gate N |
| 35520 | Downtown Boulder Station Gate P |
| 35522 | Downtown Boulder Station Gate S |
| 35523 | Marshall Rd & Creek View Way |
| 35524 | Marshall Rd & Creek View Way |
| 35525 | Marshall Rd & Main St |
| 35526 | Marshall Rd & Main St |
| 35527 | Old Rail Way & Gateway Dr |
| 35528 | Old Rail Way & Gateway Dr |
| 35529 | Main St & Gateway Dr |
| 35530 | Colfax Ave & Race St |
| 35561 | Coffman St & 4th Ave |
| 35562 | Coffman St & 4th Ave |
| 35563 | Coffman St & 6th Ave |
| 35564 | Coffman St & 6th Ave |
| 35566 | Canterbury Dr & Emma St |
| 35567 | 8th & Coffman PnR Gate F |
| 35568 | Arapahoe Rd & Beasley Dr |
| 35571 | Chestnut Pl & 28th St |
| 35572 | Chestnut Pl & 28th St |
| 35573 | 19th St & Sumac Ave |
| 35574 | 19th St & Quince Ave |
| 99850 | Downtown Boulder Station (Ar |

</details>

---

## Feed Statistics

| Metric | Count |
|--------|-------|
| Routes | 126 |
| Trips | 21,135 |
| Stops | 7,520 |
| Stop Times | 796,408 |
| Shapes | 712,357 |
| Calendar Services | 16 |

---

## Root Cause

The errors occur because RTD's fare rules in `fare_leg_rules.txt` assign a $10 airport surcharge to fare networks that include:

1. **All local fare zone stops** (7,441 stops) - every bus stop in the system
2. **All free service zone stops** (57 stops) - MallRide and downtown Denver

This means trip planners could theoretically calculate:
- $2.75 (local fare) + $10.00 (airport fare) = **$12.75 total**

---

## Conclusion

These errors exist in RTD's **currently published production feed** and do not prevent:
- Google Maps integration
- Apple Maps integration
- Transit app consumption
- GTFS spec compliance

The errors are **business logic warnings** about fare zone assignments, not structural GTFS problems.

---

*Validated against RTD production feed downloaded January 5, 2026*
