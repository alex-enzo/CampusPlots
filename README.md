# CampusPlots

A comprehensive smart contract solution for managing virtual classrooms and lecture halls for online learning institutions on the Stacks blockchain.

## Description

CampusPlots provides a decentralized platform for educational institutions to create, manage, and track virtual learning environments. The contract enables institutions to establish classrooms with designated instructors, manage student enrollments, track attendance, and organize lecture sessions in virtual halls.

## Features

- **Classroom Management**: Create and manage virtual classrooms with designated instructors and capacity limits
- **Student Enrollment**: Enroll and unenroll students with automatic capacity tracking
- **Attendance Tracking**: Record and monitor student attendance for each classroom
- **Lecture Halls**: Establish virtual lecture halls for larger gatherings and special sessions
- **Lecture Sessions**: Start and end lecture sessions with topic tracking and duration management
- **Session Attendance**: Track attendee participation in lecture sessions
- **Access Control**: Institution-based authorization for administrative functions
- **Status Management**: Toggle active/inactive status for classrooms and lecture halls

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: CampusPlots
- **Version**: 1.0.0

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed on your system
- Node.js (for running tests and scripts)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CampusPlots
```

2. Navigate to the contract directory:
```bash
cd CampusPlots_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Check the contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Classroom

```clarity
(contract-call? .CampusPlots create-classroom
    "Introduction to Blockchain"
    'ST1INSTRUCTOR123
    u30)
```

This creates a classroom with a capacity of 30 students and returns the classroom ID.

### Enrolling a Student

```clarity
(contract-call? .CampusPlots enroll-student
    u1
    'ST1STUDENT456)
```

Enrolls a student into classroom ID 1. Must be called by the institution that created the classroom.

### Recording Attendance

```clarity
(contract-call? .CampusPlots record-attendance u1)
```

Students call this function to record their attendance in classroom ID 1.

### Creating a Lecture Hall

```clarity
(contract-call? .CampusPlots create-lecture-hall
    "Main Auditorium"
    u200)
```

Creates a lecture hall with a capacity of 200 attendees.

### Starting a Lecture Session

```clarity
(contract-call? .CampusPlots start-lecture-session
    u1
    u1
    "Decentralized Finance Fundamentals"
    u120)
```

Starts a lecture session in hall ID 1 with session ID 1, lasting 120 blocks.

### Joining a Lecture Session

```clarity
(contract-call? .CampusPlots join-lecture-session u1 u1)
```

Allows any user to join an active lecture session.

## Contract Functions Documentation

### Public Functions

#### create-classroom
```clarity
(create-classroom (name (string-ascii 100)) (instructor principal) (capacity uint))
```
Creates a new virtual classroom.
- **Parameters**:
  - `name`: Classroom name (max 100 characters)
  - `instructor`: Principal address of the assigned instructor
  - `capacity`: Maximum number of students (must be > 0)
- **Returns**: `(ok classroom-id)` on success
- **Errors**: `err-invalid-capacity` if capacity is 0

#### create-lecture-hall
```clarity
(create-lecture-hall (name (string-ascii 100)) (capacity uint))
```
Creates a new lecture hall.
- **Parameters**:
  - `name`: Hall name (max 100 characters)
  - `capacity`: Maximum number of attendees (must be > 0)
- **Returns**: `(ok hall-id)` on success
- **Errors**: `err-invalid-capacity` if capacity is 0

#### enroll-student
```clarity
(enroll-student (classroom-id uint) (student principal))
```
Enrolls a student in a classroom.
- **Authorization**: Must be called by the institution that created the classroom
- **Parameters**:
  - `classroom-id`: ID of the classroom
  - `student`: Principal address of the student
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if classroom doesn't exist
  - `err-unauthorized` if caller is not the institution or classroom is inactive
  - `err-room-full` if classroom is at capacity
  - `err-already-enrolled` if student is already enrolled

#### unenroll-student
```clarity
(unenroll-student (classroom-id uint) (student principal))
```
Removes a student from a classroom.
- **Authorization**: Must be called by the institution that created the classroom
- **Parameters**:
  - `classroom-id`: ID of the classroom
  - `student`: Principal address of the student
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if classroom doesn't exist
  - `err-unauthorized` if caller is not the institution
  - `err-not-enrolled` if student is not enrolled

#### record-attendance
```clarity
(record-attendance (classroom-id uint))
```
Records attendance for the calling student.
- **Authorization**: Must be called by an enrolled student
- **Parameters**:
  - `classroom-id`: ID of the classroom
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if classroom doesn't exist
  - `err-not-enrolled` if caller is not enrolled
  - `err-unauthorized` if classroom is inactive

#### start-lecture-session
```clarity
(start-lecture-session (hall-id uint) (session-id uint) (topic (string-ascii 200)) (duration uint))
```
Starts a new lecture session in a hall.
- **Authorization**: Must be called by the institution that created the hall
- **Parameters**:
  - `hall-id`: ID of the lecture hall
  - `session-id`: Unique identifier for the session
  - `topic`: Session topic (max 200 characters)
  - `duration`: Duration in blocks
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if hall doesn't exist
  - `err-unauthorized` if caller is not the institution or hall is inactive
  - `err-already-exists` if session ID already exists for this hall

#### end-lecture-session
```clarity
(end-lecture-session (hall-id uint) (session-id uint))
```
Ends an active lecture session.
- **Authorization**: Must be called by the lecturer who started the session
- **Parameters**:
  - `hall-id`: ID of the lecture hall
  - `session-id`: ID of the session
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if session doesn't exist
  - `err-unauthorized` if caller is not the lecturer

#### join-lecture-session
```clarity
(join-lecture-session (hall-id uint) (session-id uint))
```
Allows anyone to join an active lecture session.
- **Parameters**:
  - `hall-id`: ID of the lecture hall
  - `session-id`: ID of the session
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if session doesn't exist
  - `err-unauthorized` if session is not active

#### toggle-classroom-status
```clarity
(toggle-classroom-status (classroom-id uint))
```
Toggles the active status of a classroom.
- **Authorization**: Must be called by the institution that created the classroom
- **Parameters**:
  - `classroom-id`: ID of the classroom
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if classroom doesn't exist
  - `err-unauthorized` if caller is not the institution

#### toggle-hall-status
```clarity
(toggle-hall-status (hall-id uint))
```
Toggles the active status of a lecture hall.
- **Authorization**: Must be called by the institution that created the hall
- **Parameters**:
  - `hall-id`: ID of the lecture hall
- **Returns**: `(ok true)` on success
- **Errors**:
  - `err-not-found` if hall doesn't exist
  - `err-unauthorized` if caller is not the institution

### Read-Only Functions

#### get-classroom
```clarity
(get-classroom (classroom-id uint))
```
Returns classroom details including name, institution, instructor, capacity, enrollment count, active status, and creation block.

#### get-lecture-hall
```clarity
(get-lecture-hall (hall-id uint))
```
Returns lecture hall details including name, institution, capacity, active status, and creation block.

#### get-enrollment
```clarity
(get-enrollment (classroom-id uint) (student principal))
```
Returns enrollment details for a specific student including enrollment block and attendance count.

#### get-lecture-session
```clarity
(get-lecture-session (hall-id uint) (session-id uint))
```
Returns lecture session details including lecturer, topic, start time, duration, and active status.

#### get-session-attendance
```clarity
(get-session-attendance (hall-id uint) (session-id uint) (attendee principal))
```
Returns the block height when an attendee joined a session.

#### is-student-enrolled
```clarity
(is-student-enrolled (classroom-id uint) (student principal))
```
Returns true if the student is enrolled in the specified classroom.

#### get-next-classroom-id
```clarity
(get-next-classroom-id)
```
Returns the next classroom ID that will be assigned.

#### get-next-hall-id
```clarity
(get-next-hall-id)
```
Returns the next lecture hall ID that will be assigned.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Requested resource not found |
| u102 | err-unauthorized | Caller not authorized for this operation |
| u103 | err-already-exists | Resource already exists |
| u104 | err-invalid-capacity | Capacity must be greater than zero |
| u105 | err-room-full | Classroom has reached maximum capacity |
| u106 | err-not-enrolled | Student is not enrolled in the classroom |
| u107 | err-already-enrolled | Student is already enrolled in the classroom |

## Deployment Guide

### Local Deployment (Clarinet Console)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract (automatically deployed in console)

3. Test contract calls:
```clarity
(contract-call? .CampusPlots create-classroom "Test Class" tx-sender u20)
```

### Testnet Deployment

1. Configure your testnet settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Note the contract address for frontend integration

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet deployment settings

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract on a Stacks explorer

## Security Notes

### Access Control
- Institution-based authorization ensures only the creating institution can manage their classrooms and halls
- Lecturer authorization ensures only the session creator can end sessions
- Students can only record attendance if enrolled and classroom is active

### Data Integrity
- Capacity limits prevent over-enrollment
- Duplicate enrollment prevention protects data consistency
- Active status checks prevent operations on inactive resources

### Best Practices
- Always validate classroom/hall existence before operations
- Monitor enrollment counts to prevent capacity issues
- Regularly review and audit institution permissions
- Test all functions thoroughly before mainnet deployment

### Known Limitations
- No built-in payment or fee mechanism
- Session IDs must be managed by the calling application
- No automatic cleanup of old or inactive resources
- Attendance tracking is block-based, not timestamp-based

### Recommendations
- Implement off-chain tracking for detailed analytics
- Use a systematic approach for generating unique session IDs
- Consider implementing periodic data archival strategies
- Monitor gas costs for bulk operations

## Contributing

Contributions are welcome! Please ensure:
- All tests pass before submitting pull requests
- Code follows Clarity best practices
- Documentation is updated for new features

## License

Specify your license here (e.g., MIT, Apache 2.0)

## Contact

For questions, issues, or suggestions, please open an issue in the repository.
