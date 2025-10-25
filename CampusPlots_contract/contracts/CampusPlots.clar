;; title: CampusPlots
;; version: 1.0.0
;; summary: Virtual classrooms and lecture halls for online learning institutions
;; description: This contract manages virtual learning spaces including classrooms and lecture halls,
;; allowing institutions to create, manage, and track usage of their online learning environments.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-capacity (err u104))
(define-constant err-room-full (err u105))
(define-constant err-not-enrolled (err u106))
(define-constant err-already-enrolled (err u107))

;; data vars
;;
(define-data-var next-classroom-id uint u1)
(define-data-var next-lecture-hall-id uint u1)

;; data maps
;;

;; Classroom storage
(define-map classrooms
    { classroom-id: uint }
    {
        name: (string-ascii 100),
        institution: principal,
        instructor: principal,
        capacity: uint,
        enrolled-count: uint,
        active: bool,
        created-at: uint
    }
)

;; Lecture hall storage
(define-map lecture-halls
    { hall-id: uint }
    {
        name: (string-ascii 100),
        institution: principal,
        capacity: uint,
        active: bool,
        created-at: uint
    }
)

;; Student enrollment in classrooms
(define-map classroom-enrollments
    { classroom-id: uint, student: principal }
    { enrolled-at: uint, attendance-count: uint }
)

;; Lecture hall sessions
(define-map lecture-sessions
    { hall-id: uint, session-id: uint }
    {
        lecturer: principal,
        topic: (string-ascii 200),
        start-time: uint,
        duration: uint,
        active: bool
    }
)

;; Session attendance tracking
(define-map session-attendance
    { hall-id: uint, session-id: uint, attendee: principal }
    { joined-at: uint }
)

;; public functions
;;

;; Create a new classroom
(define-public (create-classroom (name (string-ascii 100)) (instructor principal) (capacity uint))
    (let
        (
            (classroom-id (var-get next-classroom-id))
        )
        (asserts! (> capacity u0) err-invalid-capacity)
        (map-set classrooms
            { classroom-id: classroom-id }
            {
                name: name,
                institution: tx-sender,
                instructor: instructor,
                capacity: capacity,
                enrolled-count: u0,
                active: true,
                created-at: stacks-block-height
            }
        )
        (var-set next-classroom-id (+ classroom-id u1))
        (ok classroom-id)
    )
)

;; Create a new lecture hall
(define-public (create-lecture-hall (name (string-ascii 100)) (capacity uint))
    (let
        (
            (hall-id (var-get next-lecture-hall-id))
        )
        (asserts! (> capacity u0) err-invalid-capacity)
        (map-set lecture-halls
            { hall-id: hall-id }
            {
                name: name,
                institution: tx-sender,
                capacity: capacity,
                active: true,
                created-at: stacks-block-height
            }
        )
        (var-set next-lecture-hall-id (+ hall-id u1))
        (ok hall-id)
    )
)

;; Enroll a student in a classroom
(define-public (enroll-student (classroom-id uint) (student principal))
    (let
        (
            (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get institution classroom)) err-unauthorized)
        (asserts! (get active classroom) err-unauthorized)
        (asserts! (< (get enrolled-count classroom) (get capacity classroom)) err-room-full)
        (asserts! (is-none (map-get? classroom-enrollments { classroom-id: classroom-id, student: student })) err-already-enrolled)

        (map-set classroom-enrollments
            { classroom-id: classroom-id, student: student }
            { enrolled-at: stacks-block-height, attendance-count: u0 }
        )
        (map-set classrooms
            { classroom-id: classroom-id }
            (merge classroom { enrolled-count: (+ (get enrolled-count classroom) u1) })
        )
        (ok true)
    )
)

;; Remove a student from a classroom
(define-public (unenroll-student (classroom-id uint) (student principal))
    (let
        (
            (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
            (enrollment (unwrap! (map-get? classroom-enrollments { classroom-id: classroom-id, student: student }) err-not-enrolled))
        )
        (asserts! (is-eq tx-sender (get institution classroom)) err-unauthorized)

        (map-delete classroom-enrollments { classroom-id: classroom-id, student: student })
        (map-set classrooms
            { classroom-id: classroom-id }
            (merge classroom { enrolled-count: (- (get enrolled-count classroom) u1) })
        )
        (ok true)
    )
)

;; Record classroom attendance
(define-public (record-attendance (classroom-id uint))
    (let
        (
            (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
            (enrollment (unwrap! (map-get? classroom-enrollments { classroom-id: classroom-id, student: tx-sender }) err-not-enrolled))
        )
        (asserts! (get active classroom) err-unauthorized)

        (map-set classroom-enrollments
            { classroom-id: classroom-id, student: tx-sender }
            (merge enrollment { attendance-count: (+ (get attendance-count enrollment) u1) })
        )
        (ok true)
    )
)

;; Start a lecture session in a hall
(define-public (start-lecture-session (hall-id uint) (session-id uint) (topic (string-ascii 200)) (duration uint))
    (let
        (
            (hall (unwrap! (map-get? lecture-halls { hall-id: hall-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get institution hall)) err-unauthorized)
        (asserts! (get active hall) err-unauthorized)
        (asserts! (is-none (map-get? lecture-sessions { hall-id: hall-id, session-id: session-id })) err-already-exists)

        (map-set lecture-sessions
            { hall-id: hall-id, session-id: session-id }
            {
                lecturer: tx-sender,
                topic: topic,
                start-time: stacks-block-height,
                duration: duration,
                active: true
            }
        )
        (ok true)
    )
)

;; End a lecture session
(define-public (end-lecture-session (hall-id uint) (session-id uint))
    (let
        (
            (session (unwrap! (map-get? lecture-sessions { hall-id: hall-id, session-id: session-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get lecturer session)) err-unauthorized)

        (map-set lecture-sessions
            { hall-id: hall-id, session-id: session-id }
            (merge session { active: false })
        )
        (ok true)
    )
)

;; Join a lecture session
(define-public (join-lecture-session (hall-id uint) (session-id uint))
    (let
        (
            (session (unwrap! (map-get? lecture-sessions { hall-id: hall-id, session-id: session-id }) err-not-found))
        )
        (asserts! (get active session) err-unauthorized)

        (map-set session-attendance
            { hall-id: hall-id, session-id: session-id, attendee: tx-sender }
            { joined-at: stacks-block-height }
        )
        (ok true)
    )
)

;; Toggle classroom active status
(define-public (toggle-classroom-status (classroom-id uint))
    (let
        (
            (classroom (unwrap! (map-get? classrooms { classroom-id: classroom-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get institution classroom)) err-unauthorized)

        (map-set classrooms
            { classroom-id: classroom-id }
            (merge classroom { active: (not (get active classroom)) })
        )
        (ok true)
    )
)

;; Toggle lecture hall active status
(define-public (toggle-hall-status (hall-id uint))
    (let
        (
            (hall (unwrap! (map-get? lecture-halls { hall-id: hall-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get institution hall)) err-unauthorized)

        (map-set lecture-halls
            { hall-id: hall-id }
            (merge hall { active: (not (get active hall)) })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get classroom details
(define-read-only (get-classroom (classroom-id uint))
    (ok (map-get? classrooms { classroom-id: classroom-id }))
)

;; Get lecture hall details
(define-read-only (get-lecture-hall (hall-id uint))
    (ok (map-get? lecture-halls { hall-id: hall-id }))
)

;; Get student enrollment details
(define-read-only (get-enrollment (classroom-id uint) (student principal))
    (ok (map-get? classroom-enrollments { classroom-id: classroom-id, student: student }))
)

;; Get lecture session details
(define-read-only (get-lecture-session (hall-id uint) (session-id uint))
    (ok (map-get? lecture-sessions { hall-id: hall-id, session-id: session-id }))
)

;; Get session attendance
(define-read-only (get-session-attendance (hall-id uint) (session-id uint) (attendee principal))
    (ok (map-get? session-attendance { hall-id: hall-id, session-id: session-id, attendee: attendee }))
)

;; Check if student is enrolled
(define-read-only (is-student-enrolled (classroom-id uint) (student principal))
    (ok (is-some (map-get? classroom-enrollments { classroom-id: classroom-id, student: student })))
)

;; Get next classroom ID
(define-read-only (get-next-classroom-id)
    (ok (var-get next-classroom-id))
)

;; Get next lecture hall ID
(define-read-only (get-next-hall-id)
    (ok (var-get next-lecture-hall-id))
)

;; private functions
;;
