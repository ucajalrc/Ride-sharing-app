// RideSharing.cpp
// ------------------------------------------------------------
// Object-Oriented Ride Sharing System (C++)
// Demonstrates: Encapsulation, Inheritance, Polymorphism
//
// Build:  g++ -std=c++17 RideSharing.cpp -o rides
// Run:    ./rides
//
// Notes:
// - Encapsulation: private data; exposed via methods (no external mutation).
// - Inheritance: StandardRide and PremiumRide derive from Ride.
// - Polymorphism: vector<shared_ptr<Ride>> stores mixed ride types; we call
//   virtual fare() and rideDetails() through base pointers.
// ------------------------------------------------------------
#include <iostream>
#include <memory>
#include <string>
#include <vector>
#include <iomanip>
#include <sstream>  // <-- REQUIRED for std::ostringstream

using std::cout;
using std::endl;
using std::shared_ptr;
using std::make_shared;
using std::string;
using std::vector;

// ----------------------- Base Class -------------------------
class Ride {
private:
    string rideID;
    string pickupLocation;
    string dropoffLocation;
    double distanceMiles; // immutable after construction

protected:
    Ride(string id, string pickup, string dropoff, double distance)
        : rideID(std::move(id)),
          pickupLocation(std::move(pickup)),
          dropoffLocation(std::move(dropoff)),
          distanceMiles(distance) {}

public:
    virtual ~Ride() = default;

    // Read-only accessors (encapsulation)
    const string& getID()       const { return rideID; }
    const string& getPickup()   const { return pickupLocation; }
    const string& getDropoff()  const { return dropoffLocation; }
    double        getDistance() const { return distanceMiles; }

    // Polymorphic API
    virtual double fare() const = 0;

    virtual string rideDetails() const {
        std::ostringstream os;
        os << "[Ride " << getID() << "] "
           << getPickup() << " -> " << getDropoff()
           << " | " << std::fixed << std::setprecision(2)
           << getDistance() << " mi"
           << " | $" << fare();
        return os.str();
    }
};

// ------------------- Derived Classes ------------------------
class StandardRide : public Ride {
private:
    static constexpr double kBase  = 2.50;
    static constexpr double kPerMi = 1.75;

public:
    StandardRide(const string& id, const string& pickup, const string& dropoff, double miles)
        : Ride(id, pickup, dropoff, miles) {}

    double fare() const override {
        return kBase + kPerMi * getDistance();
    }

    string rideDetails() const override {
        return string("[Standard] ") + Ride::rideDetails();
    }
};

class PremiumRide : public Ride {
private:
    static constexpr double kBase      = 4.75;
    static constexpr double kPerMi     = 2.50;
    static constexpr double kSurcharge = 1.15; // 15%

public:
    PremiumRide(const string& id, const string& pickup, const string& dropoff, double miles)
        : Ride(id, pickup, dropoff, miles) {}

    double fare() const override {
        double raw = kBase + kPerMi * getDistance();
        return raw * kSurcharge;
    }

    string rideDetails() const override {
        return string("[Premium] ") + Ride::rideDetails();
    }
};

// ------------------------- Driver ---------------------------
class Driver {
private:
    string driverID;
    string name;
    double rating; // 0..5
    vector<shared_ptr<Ride>> assignedRides; // encapsulated list

public:
    Driver(string id, string nm, double rt)
        : driverID(std::move(id)), name(std::move(nm)), rating(rt) {}

    void addRide(const shared_ptr<Ride>& ride) { assignedRides.push_back(ride); }

    string getDriverInfo() const {
        std::ostringstream os;
        os << "Driver " << name << " (ID: " << driverID
           << ", Rating: " << std::fixed << std::setprecision(1) << rating << ")\n"
           << "  Rides completed: " << assignedRides.size();
        return os.str();
    }

    void listRides() const {
        for (const auto& r : assignedRides) {
            cout << "  - " << r->rideDetails() << endl;
        }
    }
};

// -------------------------- Rider ---------------------------
class Rider {
private:
    string riderID;
    string name;
    vector<shared_ptr<Ride>> requestedRides; // encapsulated list

public:
    Rider(string id, string nm) : riderID(std::move(id)), name(std::move(nm)) {}

    void requestRide(const shared_ptr<Ride>& ride) { requestedRides.push_back(ride); }

    void viewRides() const {
        cout << "Rider " << name << " (ID: " << riderID << ") history:\n";
        for (const auto& r : requestedRides) {
            cout << "  * " << r->rideDetails() << endl;
        }
    }
};

// ----------------------- Demonstration ----------------------
int main() {
    vector<shared_ptr<Ride>> rides;
    rides.push_back(make_shared<StandardRide>("R-1001", "Airport", "Downtown", 12.0));
    rides.push_back(make_shared<PremiumRide>("R-1002", "Hotel", "Museum", 4.3));
    rides.push_back(make_shared<StandardRide>("R-1003", "Uni", "Stadium", 6.7));
    rides.push_back(make_shared<PremiumRide>("R-1004", "Mall", "Harbor", 9.1));

    cout << "=== Mixed Rides (Polymorphism Demo) ===\n";
    for (const auto& r : rides) cout << r->rideDetails() << endl;

    Driver d1("D-01", "Samira Patel", 4.8);
    d1.addRide(rides[0]);
    d1.addRide(rides[2]);
    cout << "\n" << d1.getDriverInfo() << endl;
    d1.listRides();

    Rider u1("U-77", "Jordan Lee");
    u1.requestRide(rides[1]);
    u1.requestRide(rides[3]);
    cout << "\n";
    u1.viewRides();

    return 0;
}
