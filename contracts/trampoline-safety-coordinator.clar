;; Trampoline Safety Coordinator Smart Contract
;; Manages participant waivers, incident documentation, and safety protocols for indoor recreation facilities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-waiver-expired (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-severity (err u106))

;; Severity levels for incidents
(define-constant severity-minor u1)
(define-constant severity-moderate u2)
(define-constant severity-serious u3)
(define-constant severity-critical u4)
(define-constant severity-emergency u5)

;; Waiver status
(define-constant waiver-active u1)
(define-constant waiver-expired u2)
(define-constant waiver-revoked u3)

;; Protocol status
(define-constant protocol-active u1)
(define-constant protocol-suspended u2)
(define-constant protocol-deprecated u3)

;; Data Variables
(define-data-var waiver-id-nonce uint u0)
(define-data-var incident-id-nonce uint u0)
(define-data-var protocol-id-nonce uint u0)
(define-data-var staff-id-nonce uint u0)
(define-data-var zone-id-nonce uint u0)

;; Data Maps

;; Participant waivers
(define-map waivers
    { waiver-id: uint }
    {
        participant-name: (string-utf8 100),
        age: uint,
        emergency-contact: (string-ascii 50),
        medical-conditions: (string-utf8 500),
        guardian-consent: bool,
        signature-timestamp: uint,
        expiry-date: uint,
        status: uint,
        processed-by: principal,
        participant-address: (optional principal)
    }
)

;; Incident reports
(define-map incidents
    { incident-id: uint }
    {
        waiver-id: uint,
        zone-location: (string-ascii 100),
        injury-description: (string-utf8 1000),
        severity-level: uint,
        witness-statements: (string-utf8 500),
        response-actions: (string-utf8 500),
        reported-by: principal,
        incident-timestamp: uint,
        medical-attention-required: bool,
        follow-up-required: bool
    }
)

;; Safety protocols
(define-map safety-protocols
    { protocol-id: uint }
    {
        protocol-name: (string-ascii 100),
        protocol-version: (string-ascii 20),
        description: (string-utf8 1000),
        requirements: (string-utf8 500),
        implementation-date: uint,
        status: uint,
        created-by: principal,
        last-updated: uint
    }
)

;; Staff training records
(define-map staff-records
    { staff-id: uint }
    {
        staff-name: (string-utf8 100),
        staff-address: principal,
        certifications: (string-utf8 300),
        training-completed: (list 10 uint),
        hire-date: uint,
        is-active: bool,
        last-training-date: uint
    }
)

;; Facility zones risk tracking
(define-map facility-zones
    { zone-id: uint }
    {
        zone-name: (string-ascii 100),
        zone-description: (string-utf8 300),
        equipment-list: (string-utf8 500),
        incident-count: uint,
        risk-score: uint,
        last-inspection: uint,
        is-operational: bool
    }
)

;; Protocol compliance tracking
(define-map protocol-compliance
    { protocol-id: uint, staff-id: uint }
    {
        training-completed: bool,
        completion-date: uint,
        compliance-score: uint,
        last-assessment: uint
    }
)

;; Visit session tracking (links waivers to facility visits)
(define-map visit-sessions
    { session-id: uint }
    {
        waiver-id: uint,
        check-in-time: uint,
        check-out-time: (optional uint),
        zones-visited: (list 10 uint),
        incidents-occurred: (list 5 uint)
    }
)

(define-data-var session-id-nonce uint u0)

;; Read-only functions

(define-read-only (get-waiver-details (waiver-id uint))
    (map-get? waivers { waiver-id: waiver-id })
)

(define-read-only (get-incident-details (incident-id uint))
    (map-get? incidents { incident-id: incident-id })
)

(define-read-only (get-protocol-details (protocol-id uint))
    (map-get? safety-protocols { protocol-id: protocol-id })
)

(define-read-only (get-staff-details (staff-id uint))
    (map-get? staff-records { staff-id: staff-id })
)

(define-read-only (get-zone-details (zone-id uint))
    (map-get? facility-zones { zone-id: zone-id })
)

(define-read-only (get-protocol-compliance (protocol-id uint) (staff-id uint))
    (map-get? protocol-compliance { protocol-id: protocol-id, staff-id: staff-id })
)

(define-read-only (get-visit-session (session-id uint))
    (map-get? visit-sessions { session-id: session-id })
)

(define-read-only (get-current-waiver-nonce)
    (ok (var-get waiver-id-nonce))
)

(define-read-only (get-current-incident-nonce)
    (ok (var-get incident-id-nonce))
)

(define-read-only (get-zone-safety-score (zone-id uint))
    (let
        (
            (zone-data (unwrap! (map-get? facility-zones { zone-id: zone-id }) err-not-found))
        )
        (ok (get risk-score zone-data))
    )
)

;; Public functions

;; Process participant waiver
(define-public (process-waiver
    (participant-name (string-utf8 100))
    (age uint)
    (emergency-contact (string-ascii 50))
    (medical-conditions (string-utf8 500))
    (guardian-consent bool)
    (expiry-days uint))
    (let
        (
            (new-waiver-id (+ (var-get waiver-id-nonce) u1))
            (expiry-block (+ block-height (* expiry-days u144)))
        )
        (asserts! (> (len participant-name) u0) err-invalid-input)
        (asserts! (> age u0) err-invalid-input)
        (asserts! (or (>= age u18) guardian-consent) err-invalid-input)
        
        (map-set waivers
            { waiver-id: new-waiver-id }
            {
                participant-name: participant-name,
                age: age,
                emergency-contact: emergency-contact,
                medical-conditions: medical-conditions,
                guardian-consent: guardian-consent,
                signature-timestamp: block-height,
                expiry-date: expiry-block,
                status: waiver-active,
                processed-by: tx-sender,
                participant-address: (some tx-sender)
            }
        )
        (var-set waiver-id-nonce new-waiver-id)
        (ok new-waiver-id)
    )
)

;; Update waiver status
(define-public (update-waiver-status (waiver-id uint) (new-status uint))
    (let
        (
            (waiver-data (unwrap! (map-get? waivers { waiver-id: waiver-id }) err-not-found))
        )
        (asserts! (is-eq (get processed-by waiver-data) tx-sender) err-unauthorized)
        (asserts! (<= new-status waiver-revoked) err-invalid-input)
        
        (map-set waivers
            { waiver-id: waiver-id }
            (merge waiver-data { status: new-status })
        )
        (ok true)
    )
)

;; Document incident
(define-public (document-incident
    (waiver-id uint)
    (zone-location (string-ascii 100))
    (injury-description (string-utf8 1000))
    (severity-level uint)
    (witness-statements (string-utf8 500))
    (response-actions (string-utf8 500))
    (medical-attention-required bool)
    (follow-up-required bool))
    (let
        (
            (new-incident-id (+ (var-get incident-id-nonce) u1))
            (waiver-data (unwrap! (map-get? waivers { waiver-id: waiver-id }) err-not-found))
        )
        (asserts! (is-eq (get status waiver-data) waiver-active) err-waiver-expired)
        (asserts! (and (>= severity-level severity-minor) (<= severity-level severity-emergency)) err-invalid-severity)
        (asserts! (> (len injury-description) u0) err-invalid-input)
        
        (map-set incidents
            { incident-id: new-incident-id }
            {
                waiver-id: waiver-id,
                zone-location: zone-location,
                injury-description: injury-description,
                severity-level: severity-level,
                witness-statements: witness-statements,
                response-actions: response-actions,
                reported-by: tx-sender,
                incident-timestamp: block-height,
                medical-attention-required: medical-attention-required,
                follow-up-required: follow-up-required
            }
        )
        (var-set incident-id-nonce new-incident-id)
        (ok new-incident-id)
    )
)

;; Register safety protocol
(define-public (register-protocol
    (protocol-name (string-ascii 100))
    (protocol-version (string-ascii 20))
    (description (string-utf8 1000))
    (requirements (string-utf8 500)))
    (let
        (
            (new-protocol-id (+ (var-get protocol-id-nonce) u1))
        )
        (asserts! (> (len protocol-name) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)
        
        (map-set safety-protocols
            { protocol-id: new-protocol-id }
            {
                protocol-name: protocol-name,
                protocol-version: protocol-version,
                description: description,
                requirements: requirements,
                implementation-date: block-height,
                status: protocol-active,
                created-by: tx-sender,
                last-updated: block-height
            }
        )
        (var-set protocol-id-nonce new-protocol-id)
        (ok new-protocol-id)
    )
)

;; Update protocol
(define-public (update-protocol
    (protocol-id uint)
    (new-description (string-utf8 1000))
    (new-requirements (string-utf8 500)))
    (let
        (
            (protocol-data (unwrap! (map-get? safety-protocols { protocol-id: protocol-id }) err-not-found))
        )
        (asserts! (or (is-eq (get created-by protocol-data) tx-sender) (is-eq tx-sender contract-owner)) err-unauthorized)
        
        (map-set safety-protocols
            { protocol-id: protocol-id }
            (merge protocol-data {
                description: new-description,
                requirements: new-requirements,
                last-updated: block-height
            })
        )
        (ok true)
    )
)

;; Register staff member
(define-public (register-staff
    (staff-name (string-utf8 100))
    (staff-address principal)
    (certifications (string-utf8 300)))
    (let
        (
            (new-staff-id (+ (var-get staff-id-nonce) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> (len staff-name) u0) err-invalid-input)
        
        (map-set staff-records
            { staff-id: new-staff-id }
            {
                staff-name: staff-name,
                staff-address: staff-address,
                certifications: certifications,
                training-completed: (list ),
                hire-date: block-height,
                is-active: true,
                last-training-date: block-height
            }
        )
        (var-set staff-id-nonce new-staff-id)
        (ok new-staff-id)
    )
)

;; Record protocol compliance
(define-public (record-compliance
    (protocol-id uint)
    (staff-id uint)
    (compliance-score uint))
    (let
        (
            (protocol-data (unwrap! (map-get? safety-protocols { protocol-id: protocol-id }) err-not-found))
            (staff-data (unwrap! (map-get? staff-records { staff-id: staff-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= compliance-score u100) err-invalid-input)
        
        (map-set protocol-compliance
            { protocol-id: protocol-id, staff-id: staff-id }
            {
                training-completed: true,
                completion-date: block-height,
                compliance-score: compliance-score,
                last-assessment: block-height
            }
        )
        (ok true)
    )
)

;; Register facility zone
(define-public (register-zone
    (zone-name (string-ascii 100))
    (zone-description (string-utf8 300))
    (equipment-list (string-utf8 500)))
    (let
        (
            (new-zone-id (+ (var-get zone-id-nonce) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> (len zone-name) u0) err-invalid-input)
        
        (map-set facility-zones
            { zone-id: new-zone-id }
            {
                zone-name: zone-name,
                zone-description: zone-description,
                equipment-list: equipment-list,
                incident-count: u0,
                risk-score: u0,
                last-inspection: block-height,
                is-operational: true
            }
        )
        (var-set zone-id-nonce new-zone-id)
        (ok new-zone-id)
    )
)

;; Update zone incident count and risk score
(define-public (update-zone-metrics (zone-id uint) (new-risk-score uint))
    (let
        (
            (zone-data (unwrap! (map-get? facility-zones { zone-id: zone-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-risk-score u100) err-invalid-input)
        
        (map-set facility-zones
            { zone-id: zone-id }
            (merge zone-data {
                incident-count: (+ (get incident-count zone-data) u1),
                risk-score: new-risk-score
            })
        )
        (ok true)
    )
)

;; Update zone operational status
(define-public (update-zone-status (zone-id uint) (is-operational bool))
    (let
        (
            (zone-data (unwrap! (map-get? facility-zones { zone-id: zone-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set facility-zones
            { zone-id: zone-id }
            (merge zone-data { is-operational: is-operational })
        )
        (ok true)
    )
)

;; Record zone inspection
(define-public (record-inspection (zone-id uint))
    (let
        (
            (zone-data (unwrap! (map-get? facility-zones { zone-id: zone-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set facility-zones
            { zone-id: zone-id }
            (merge zone-data { last-inspection: block-height })
        )
        (ok true)
    )
)

;; Create visit session
(define-public (create-visit-session (waiver-id uint))
    (let
        (
            (new-session-id (+ (var-get session-id-nonce) u1))
            (waiver-data (unwrap! (map-get? waivers { waiver-id: waiver-id }) err-not-found))
        )
        (asserts! (is-eq (get status waiver-data) waiver-active) err-waiver-expired)
        (asserts! (< block-height (get expiry-date waiver-data)) err-waiver-expired)
        
        (map-set visit-sessions
            { session-id: new-session-id }
            {
                waiver-id: waiver-id,
                check-in-time: block-height,
                check-out-time: none,
                zones-visited: (list ),
                incidents-occurred: (list )
            }
        )
        (var-set session-id-nonce new-session-id)
        (ok new-session-id)
    )
)

;; End visit session
(define-public (end-visit-session (session-id uint))
    (let
        (
            (session-data (unwrap! (map-get? visit-sessions { session-id: session-id }) err-not-found))
        )
        (asserts! (is-none (get check-out-time session-data)) err-already-exists)
        
        (map-set visit-sessions
            { session-id: session-id }
            (merge session-data { check-out-time: (some block-height) })
        )
        (ok true)
    )
)

;; Update staff active status
(define-public (update-staff-status (staff-id uint) (is-active bool))
    (let
        (
            (staff-data (unwrap! (map-get? staff-records { staff-id: staff-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set staff-records
            { staff-id: staff-id }
            (merge staff-data { is-active: is-active })
        )
        (ok true)
    )
)

;; Update protocol status
(define-public (update-protocol-status (protocol-id uint) (new-status uint))
    (let
        (
            (protocol-data (unwrap! (map-get? safety-protocols { protocol-id: protocol-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-status protocol-deprecated) err-invalid-input)
        
        (map-set safety-protocols
            { protocol-id: protocol-id }
            (merge protocol-data { status: new-status })
        )
        (ok true)
    )
)

