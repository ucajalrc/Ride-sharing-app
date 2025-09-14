# Ride Sharing System — C++ & Smalltalk

Implements a class-based Ride Sharing System in **C++** and **Smalltalk (GNU Smalltalk)** demonstrating:
- **Encapsulation** (private state, access via methods)
- **Inheritance** (StandardRide, PremiumRide subclass Ride)
- **Polymorphism** (store mixed ride types and call `fare` / `rideDetails` uniformly)

## Structure

```text
├── cpp/
│   └── RideSharing.cpp   
├── smalltalk/
│   └── RideSharing.st
├── report/
│   └── OOP_Ride_Sharing_Report.pdf
└── README.md
```

## Build & Run

### C++
```bash
cd cpp
g++ -std=c++17 RideSharing.cpp -o rides
./rides
```

### Smalltalk (GNU Smalltalk)
bash
```
brew install gnu-smalltalk      # macOS
cd smalltalk
gst RideSharing.st
```

## Notes

- Smalltalk source uses the .st extension and prints via Stdout.
- C++ uses virtual methods and std::shared_ptr<Ride> for polymorphism.
