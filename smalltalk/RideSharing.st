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

"========================
  Base Class: Ride
========================"
Object subclass: Ride [
  | rideID pickupLocation dropoffLocation distanceMiles |

  "Construction"
  Ride class >> id: anId pickup: p dropoff: d distance: miles [
    ^ self new
      setRideID: anId pickup: p dropoff: d distance: miles;
      yourself
  ]

  setRideID: anId pickup: p dropoff: d distance: miles [
    rideID := anId.
    pickupLocation := p.
    dropoffLocation := d.
    "ensure float"
    distanceMiles := miles asFloat.
  ]

  "Encapsulated readers"
  id        [ ^ rideID ]
  pickup    [ ^ pickupLocation ]
  dropoff   [ ^ dropoffLocation ]
  distance  [ ^ distanceMiles ]

  "Polymorphic protocol"
  fare [ self subclassResponsibility ]

  "Shared details text with explicit formatting"
  rideCoreDetailsString [
    | distTxt fareTxt |
    distTxt := (self distance) printShowingDecimalPlaces: 2.
    fareTxt := (self fare) printShowingDecimalPlaces: 2.
    ^ 'Ride ', self id, ': ', self pickup, ' -> ', self dropoff,
      ' | ', distTxt, ' mi | $', fareTxt
  ]
].

"========================
  StandardRide
========================"
Ride subclass: StandardRide [
  StandardRide class >> perMile [ ^ 2.00 ]  "USD/mi"

  fare [
    ^ (self class perMile asFloat) * self distance
  ]

  rideDetails [
    ^ '[Standard] ', self rideCoreDetailsString
  ]
].

"========================
  PremiumRide
========================"
Ride subclass: PremiumRide [
  PremiumRide class >> perMile   [ ^ 3.00 ]
  PremiumRide class >> surcharge [ ^ 1.10 ]  "10% uplift"

  fare [
    ^ ((self class perMile asFloat) * self distance) * (self class surcharge asFloat)
  ]

  rideDetails [
    ^ '[Premium]  ', self rideCoreDetailsString
  ]
].

"========================
  Driver
========================"
Object subclass: Driver [
  | driverID name rating assignedRides |

  Driver class >> id: anId name: aName rating: aRating [
    ^ self new
      setDriverID: anId name: aName rating: aRating;
      yourself
  ]

  setDriverID: anId name: aName rating: aRating [
    driverID := anId.
    name := aName.
    rating := aRating asFloat.
    assignedRides := OrderedCollection new.
  ]

  addRide: aRide [ assignedRides add: aRide ]

  infoString [
    | ratingTxt |
    ratingTxt := rating printShowingDecimalPlaces: 1.
    ^ 'Driver ', name, ' (ID: ', driverID, ') | Rating: ', ratingTxt
  ]

  listRides [
    Transcript show: 'Completed Rides:'; cr.
    assignedRides isEmpty
      ifTrue: [ Transcript show: '  (none)'; cr ]
      ifFalse: [
        assignedRides do: [:r |
          Transcript show: '  - '; show: r rideDetails; cr ].
      ].
    Transcript cr.  "blank line"
  ]
].

"========================
  Rider
========================"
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
    Transcript cr.  "blank line"
  ]
].

"========================
  Demo Script (main)
========================"
| rides d1 u1 |
rides := OrderedCollection new.

"Create rides (floats only; simple multiplication for fares)"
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