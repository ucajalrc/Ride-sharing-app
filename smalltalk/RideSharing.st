"RideSharing.st
 ------------------------------------------------------------
 Object-Oriented Ride Sharing System (Smalltalk / GNU Smalltalk)
 Demonstrates: Encapsulation, Inheritance, Polymorphism
 
 Run:
   gst RideSharing.st

 Notes:
 - Encapsulation: instance variables are private; access via methods.
 - Inheritance: StandardRide and PremiumRide subclass Ride.
 - Polymorphism: a single collection stores mixed ride types; messages
   fare and rideDetails are sent uniformly.
 ------------------------------------------------------------"

"============================================================
  Base Class: Ride
  - Stores distance as integer hundredths of a mile (e.g., 12.0 mi -> 1200)
  - Subclasses compute fare in cents (integer)
  - All display uses integer-based formatters (no float print)
============================================================"
Object subclass: Ride [
  | rideID pickupLocation dropoffLocation distanceHundredths |

  "----------------------- Constructors ----------------------"
  Ride class >> id: anId pickup: p dropoff: d distance: milesNumber [
    "milesNumber may be float; store as integer hundredths to avoid float printing later"
    | dHundredths |
    dHundredths := (((milesNumber asFloat) * 100.0) + 0.5) asInteger.  "rounded hundredths"
    ^ self new
      setRideID: anId pickup: p dropoff: d distanceHundredths: dHundredths;
      yourself
  ]

  setRideID: anId pickup: p dropoff: d distanceHundredths: dHundredths [
    rideID := anId.
    pickupLocation := p.
    dropoffLocation := d.
    distanceHundredths := dHundredths.
  ]

  "------------------- Encapsulated readers ------------------"
  id                      [ ^ rideID ]
  pickup                  [ ^ pickupLocation ]
  dropoff                 [ ^ dropoffLocation ]
  distanceHundredths      [ ^ distanceHundredths ]

  "Readable distance such as '12.00' built purely from integers"
  distanceString [
    | whole frac |
    whole := distanceHundredths // 100.
    frac  := distanceHundredths \\ 100.
    ^ whole printString , '.' , (frac < 10 ifTrue: ['0'] ifFalse: ['']) , frac printString
  ]

  "------------------ Polymorphic protocol -------------------"
  "Subclasses must return fare in integer cents"
  fareCents [ self subclassResponsibility ]

  "Build human-friendly '$xx.yy' from integer cents"
  fareString [
    | cents whole frac |
    cents := self fareCents.
    whole := cents // 100.
    frac  := cents \\ 100.
    ^ '$', whole printString, '.', (frac < 10 ifTrue: ['0'] ifFalse: ['']), frac printString
  ]

  "Core line with standardized formatting (subclasses add a tag)"
  rideCoreDetailsString [
    ^ 'Ride ', self id, ': ', self pickup, ' -> ', self dropoff,
      ' | ', self distanceString, ' mi | ', self fareString
  ]
].

"============================================================
  StandardRide
  - $2.00 per mile
  - fareCents = rateCents * distanceHundredths / 100 (rounded)
============================================================"
Ride subclass: StandardRide [
  StandardRide class >> perMileCents [ ^ 200 ]  "2.00 USD = 200 cents"

  fareCents [
    | cents |
    cents := (self class perMileCents * self distanceHundredths + 50) // 100. "round .5 up"
    ^ cents
  ]

  rideDetails [ ^ '[Standard] ', self rideCoreDetailsString ]
].

"============================================================
  PremiumRide
  - $3.00 per mile with +10% surcharge
  - baseCents = 300 * distanceHundredths / 100, then uplift 10%
============================================================"
Ride subclass: PremiumRide [
  PremiumRide class >> perMileCents [ ^ 300 ]  "3.00 USD"
  PremiumRide class >> upliftPct    [ ^ 110 ]  "110% (10% surcharge)"

  fareCents [
    | base uplifted |
    base := (self class perMileCents * self distanceHundredths + 50) // 100.
    uplifted := (base * (self class upliftPct) + 50) // 100.
    ^ uplifted
  ]

  rideDetails [ ^ '[Premium]  ', self rideCoreDetailsString ]
].

"============================================================
  Driver
  - Keeps assigned rides private
  - Rating stored as integer tenths (e.g., 4.7 -> 47)
============================================================"
Object subclass: Driver [
  | driverID name ratingTenths assignedRides |

  Driver class >> id: anId name: aName rating: ratingNumber [
    "Store rating as integer tenths to avoid float formatting (4.7 -> 47)"
    | tenths |
    tenths := (((ratingNumber asFloat) * 10.0) + 0.5) asInteger.
    ^ self new
      setDriverID: anId name: aName ratingTenths: tenths;
      yourself
  ]

  setDriverID: anId name: aName ratingTenths: tenths [
    driverID := anId.
    name := aName.
    ratingTenths := tenths.
    assignedRides := OrderedCollection new.
  ]

  addRide: aRide [ assignedRides add: aRide ]

  ratingString [
    | whole frac |
    whole := ratingTenths // 10.
    frac  := ratingTenths \\ 10.
    ^ whole printString, '.', frac printString
  ]

  infoString [
    ^ 'Driver ', name, ' (ID: ', driverID, ') | Rating: ', self ratingString
  ]

  listRides [
    Transcript show: 'Completed Rides:'; cr.
    assignedRides isEmpty
      ifTrue: [ Transcript show: '  (none)'; cr ]
      ifFalse: [
        assignedRides do: [:r |
          Transcript show: '  - '; show: r rideDetails; cr ].
      ].
    Transcript cr.
  ]
].

"============================================================
  Rider
  - Keeps requested rides private
============================================================"
Object subclass: Rider [
  | riderID name requestedRides |

  Rider class >> id: anId name: aName [
    ^ self new
      setRiderID: anId name: aName;
      yourself
  ]

  setRiderID: anId name: aName [
    riderID := anId.
    name := aName.
    requestedRides := OrderedCollection new.
  ]

  requestRide: aRide [ requestedRides add: aRide ]

  viewRides [
    Transcript show: 'Rider '; show: name; show: ' (ID: '; show: riderID; show: ')'; cr.
    Transcript show: 'Requested Rides:'; cr.
    requestedRides isEmpty
      ifTrue: [ Transcript show: '  (none)'; cr ]
      ifFalse: [
        requestedRides do: [:r |
          Transcript show: '  * '; show: r rideDetails; cr ].
      ].
    Transcript cr.
  ]
].

"============================================================
  Demo Script (main)
============================================================"
| rides d1 u1 |
rides := OrderedCollection new.

"Create rides (input distances as floats; class converts to integer hundredths)"
rides add: (StandardRide id: 'R-2001' pickup: 'Airport' dropoff: 'Downtown' distance: 12.0).
rides add: (PremiumRide  id: 'R-2002' pickup: 'Hotel'   dropoff: 'Museum'   distance: 4.3).
rides add: (StandardRide id: 'R-2003' pickup: 'Uni'     dropoff: 'Stadium'  distance: 6.7).
rides add: (PremiumRide  id: 'R-2004' pickup: 'Mall'    dropoff: 'Harbor'   distance: 9.1).

Transcript show: '=== Mixed Rides (Polymorphism Demo) ==='; cr; cr.
rides do: [:r | Transcript show: r rideDetails; cr ].
Transcript cr.

d1 := Driver id: 'D-11' name: 'Alex Morgan' rating: 4.7.
d1 addRide: (rides at: 1).
d1 addRide: (rides at: 3).

Transcript show: '=== Driver Info ==='; cr; cr.
Transcript show: d1 infoString; cr.
d1 listRides.

u1 := Rider id: 'U-88' name: 'Taylor Kim'.
u1 requestRide: (rides at: 2).
u1 requestRide: (rides at: 4).

Transcript show: '=== Rider History ==='; cr; cr.
u1 viewRides.

"End of file"