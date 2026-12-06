# Commercial Gym Database

A relational database for a multi-location commercial gym chain, built in Microsoft SQL Server (T-SQL) as a group project for **DAMG 6210 – Data Management and Database Design**.

It covers the main parts of running a gym: members and memberships, staff and payroll, class scheduling, personal training, facilities and equipment maintenance, vendors, and billing and payments.

---

## At a glance

| | |
|---|---|
| **Platform** | Microsoft SQL Server (T-SQL) |
| **Database name** | `CommercialGymDB` |
| **Tables** | 33 |
| **Views** | 2 |
| **User-defined functions** | 2 |
| **Sample data** | 8–20 rows per table |

---

## How to run it

1. Open the build script in SQL Server Management Studio (SSMS) or Azure Data Studio.
2. Run the whole script.

The script creates `CommercialGymDB` if it doesn't already exist. It then drops every table and function and rebuilds them with sample data, so you can run it as many times as you like and always get a clean copy.

Tables are dropped child-first and created parent-first, so foreign keys never block a rebuild.

---

## Data model

### People
`Person` holds everyone's shared details: name, contact information and emergency contact. Each customer or employee also has a row in a subtype table that uses the same ID:

- **Customer**: first visit date and member status
- **Employee**: role, manager (self-referencing), employment type, hire and termination dates

### Locations and regions
- **Region**: the geographic regions clubs are grouped into
- **Location**: each club, with its region and club class (Silver, Gold, Platinum or Diamond)
- **Amenity** and **LocationAmenity**: a many-to-many link recording which clubs have which amenities (pools, saunas, courts, cafés)

### Memberships and promotions
- **MembershipPlan**: plan catalog with contract length, monthly fee and enrollment fee
- **Promotion**: discounts and free-month offers with active date ranges
- **Membership**: a customer's membership, linking customer, plan and an optional promotion, with renewal and cancellation tracking

### Classes and training
- **FitnessClass**: class catalog with level, duration and maximum capacity
- **classSchedule**: scheduled sessions by location, room and instructor
- **classBooking**: customer bookings for scheduled sessions
- **TrainingPackage**: personal training packages
- **CustomerTrainingPackage**: packages customers have bought, with sessions used and an expiration date

### Staff operations
- **EmployeeRole**: job roles
- **PayRate**: pay history per employee (salary, hourly or per session) with effective dates
- **TimeCard**: clock-in and clock-out records by location
- **CheckIn**: customer visits by location and check-in method

### Facilities and vendors
- **Assets**: equipment at each club, with acquisition cost, warranty and last maintenance date
- **Maintenance**: work orders on assets, with the assigned employee and a closure code
- **MaintenanceClosure**: closure reason codes, such as repaired by an employee or replaced by a vendor
- **Vendor**: service vendors (cleaning, security, HVAC, equipment repair)
- **vendorContract**: vendor contracts with billing frequency and status

### Billing and payments
- **Invoice** and **InvoiceLineItem**: customer invoices and their line items
- **PaymentVendor**: payment processors
- **PaymentMethod**: customers' stored payment methods
- **Transaction**: payment attempts, with fees and settlement details
- **TransactionStatus**: status codes such as Approved, Declined and Refunded
- **InvoiceTransaction**: applies payments to invoices, so one invoice can be paid in several transactions
- **ExpenseType** and **OperationalExpense**: club operating costs (rent, utilities, payroll, and so on)

---

## Design highlights

**Data integrity**
- Every relationship is enforced with a named foreign key.
- `CHECK` constraints enforce business rules, for example:
  - End dates can't come before start dates.
  - A percent-off promotion can't exceed 100%.
  - Hourly pay must meet the federal minimum wage.
  - A customer can't use more training sessions than they bought.
  - An employee can't be their own manager.
- Alternate keys are enforced with `UNIQUE` constraints, including person email, location name, plan name and invoice number.

**Computed columns**
- `FitnessClass.durationHours`: class length converted from minutes to hours
- `Customer.daysSinceFirstVisit`: days since the customer's first visit
- `CustomerTrainingPackage.ExpirationDate`: purchase date plus the package's duration

**User-defined functions**
- `fn_ClassCapacityValid`: used in a `CHECK` constraint so a scheduled session can't hold more people than its class allows
- `fn_PackageExpirationDate`: calculates when a training package expires

**Views**
- `vw_AssetStatusByRegion`: each asset with its location, region, vendor and current status. An asset shows as *Undergoing Maintenance* if it has a work order without a closed date, and as *Functional* otherwise.
- `vw_CustomerBillingSummary`: each customer's invoice count, total billed (void invoices excluded) and first and last invoice dates

---

## Sample data

The sample data is consistent across tables. Invoice line items match the plans and training packages customers bought, transactions match their invoices, and each work order's location matches its asset's location. Joins and views therefore return realistic results.

---

## Known simplifications

- `Assets.manufacturerID` stores the ID of the vendor that supplies or services the asset. The data model has no separate Manufacturer table.
- `Assets.lastMaintenanceDt` is stored as a plain date. It could instead be calculated from the latest closed `Maintenance` work order.
