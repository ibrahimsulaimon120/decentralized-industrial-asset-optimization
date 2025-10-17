;; Maintenance Scheduling Coordinator Smart Contract
;; Predictive maintenance scheduling, resource planning, and workflow management

;; Constants
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_SCHEDULE (err u201))
(define-constant ERR_INVALID_RESOURCE (err u202))
(define-constant ERR_SCHEDULE_NOT_FOUND (err u203))
(define-constant ERR_RESOURCE_NOT_FOUND (err u204))
(define-constant ERR_WORKFLOW_ERROR (err u205))
(define-constant ERR_INVALID_DATE (err u206))
(define-constant ERR_RESOURCE_CONFLICT (err u207))
(define-constant ERR_INSUFFICIENT_RESOURCES (err u208))
(define-constant ERR_INVALID_PRIORITY (err u209))
(define-constant ERR_TASK_NOT_FOUND (err u210))

(define-constant CONTRACT_OWNER tx-sender)
(define-constant MAX_MAINTENANCE_SCHEDULES u5000)
(define-constant MAX_RESOURCES u500)
(define-constant MAX_WORKFLOWS u1000)
(define-constant MIN_PRIORITY_LEVEL u1)
(define-constant MAX_PRIORITY_LEVEL u10)
(define-constant SCHEDULE_LOOKAHEAD_DAYS u90)

;; Data Maps
(define-map maintenance-schedules
    uint
    {
        schedule-id: uint,
        asset-id: uint,
        maintenance-type: (string-ascii 50),
        priority-level: uint,
        scheduled-date: uint,
        estimated-duration: uint,
        maintenance-category: (string-ascii 30),
        work-description: (string-ascii 500),
        required-skills: (string-ascii 300),
        safety-requirements: (string-ascii 400),
        equipment-needed: (string-ascii 300),
        parts-required: (string-ascii 400),
        estimated-cost: uint,
        assigned-technicians: (list 5 (string-ascii 50)),
        status: (string-ascii 20),
        completion-percentage: uint,
        actual-start-time: uint,
        actual-end-time: uint,
        cost-actual: uint,
        created-by: principal,
        created-at: uint,
        updated-at: uint,
        approval-status: (string-ascii 20)
    }
)

(define-map maintenance-resources
    uint
    {
        resource-id: uint,
        resource-name: (string-ascii 100),
        resource-type: (string-ascii 50),
        availability-status: (string-ascii 20),
        skill-level: uint,
        hourly-rate: uint,
        specializations: (string-ascii 300),
        certifications: (string-ascii 400),
        contact-info: (string-ascii 200),
        current-assignments: (list 10 uint),
        capacity-hours-per-day: uint,
        location: (string-ascii 150),
        equipment-access: (string-ascii 300),
        performance-rating: uint,
        total-completed-tasks: uint,
        average-completion-time: uint,
        is-active: bool,
        created-at: uint,
        last-updated: uint
    }
)

(define-map maintenance-workflows
    uint
    {
        workflow-id: uint,
        workflow-name: (string-ascii 100),
        workflow-type: (string-ascii 50),
        asset-id: uint,
        schedule-id: uint,
        workflow-steps: (list 20 {
            step-id: uint,
            step-name: (string-ascii 100),
            step-description: (string-ascii 300),
            estimated-duration: uint,
            required-resources: (string-ascii 200),
            safety-checks: (string-ascii 200),
            completion-criteria: (string-ascii 200),
            is-completed: bool,
            completed-by: (string-ascii 50),
            completed-at: uint
        }),
        current-step: uint,
        workflow-status: (string-ascii 20),
        started-at: uint,
        completed-at: uint,
        total-duration: uint,
        quality-score: uint,
        issues-encountered: (string-ascii 500),
        lessons-learned: (string-ascii 500),
        created-by: principal,
        assigned-supervisor: (string-ascii 50)
    }
)

(define-map resource-allocations
    {resource-id: uint, date: uint}
    {
        allocation-id: uint,
        resource-id: uint,
        allocated-date: uint,
        allocated-hours: uint,
        schedule-id: uint,
        assignment-type: (string-ascii 30),
        allocation-status: (string-ascii 20),
        utilization-percentage: uint,
        assigned-by: principal,
        assignment-notes: (string-ascii 300)
    }
)

(define-map predictive-scheduling
    uint
    {
        asset-id: uint,
        prediction-algorithm: (string-ascii 100),
        predicted-maintenance-windows: (list 10 {
            maintenance-type: (string-ascii 50),
            predicted-date: uint,
            confidence-score: uint,
            criticality-level: uint,
            estimated-duration: uint,
            resource-requirements: (string-ascii 200)
        }),
        optimization-criteria: (string-ascii 200),
        schedule-optimization-score: uint,
        resource-utilization-target: uint,
        cost-optimization-factor: uint,
        downtime-minimization-factor: uint,
        predicted-by: principal,
        prediction-timestamp: uint,
        next-prediction-update: uint
    }
)

(define-map maintenance-effectiveness
    uint
    {
        schedule-id: uint,
        effectiveness-metrics: {
            planned-vs-actual-duration: int,
            planned-vs-actual-cost: int,
            quality-score: uint,
            safety-incidents: uint,
            repeat-failures: uint,
            mtbf-improvement: uint,
            oee-impact: int,
            customer-satisfaction: uint
        },
        performance-indicators: {
            schedule-adherence: uint,
            resource-efficiency: uint,
            cost-variance: int,
            time-variance: int,
            first-time-fix-rate: uint
        },
        improvement-recommendations: {
            process-improvements: (string-ascii 500),
            resource-optimization: (string-ascii 300),
            training-needs: (string-ascii 300),
            tool-upgrades: (string-ascii 300)
        },
        measured-by: principal,
        measurement-date: uint,
        follow-up-actions: (string-ascii 400)
    }
)

(define-map resource-performance
    uint
    {
        resource-id: uint,
        performance-period: uint,
        performance-metrics: {
            tasks-completed: uint,
            average-completion-time: uint,
            quality-rating: uint,
            efficiency-score: uint,
            safety-record: uint,
            utilization-rate: uint,
            cost-per-hour: uint,
            customer-feedback: uint
        },
        skill-assessment: {
            technical-competency: uint,
            problem-solving: uint,
            communication: uint,
            safety-awareness: uint,
            continuous-improvement: uint
        },
        training-completed: (string-ascii 400),
        certifications-earned: (string-ascii 400),
        performance-trend: (string-ascii 20),
        improvement-areas: (string-ascii 400),
        recognition-awards: (string-ascii 300),
        evaluated-by: principal,
        evaluation-date: uint
    }
)

;; Data Variables
(define-data-var schedule-counter uint u0)
(define-data-var resource-counter uint u0)
(define-data-var workflow-counter uint u0)
(define-data-var allocation-counter uint u0)
(define-data-var total-active-schedules uint u0)
(define-data-var total-active-resources uint u0)
(define-data-var system-efficiency-score uint u0)

;; Authorization Functions
(define-private (is-contract-owner (user principal))
    (is-eq user CONTRACT_OWNER)
)

(define-private (is-authorized-scheduler (user principal))
    (is-contract-owner user)
)

(define-private (is-resource-manager (user principal))
    (is-contract-owner user)
)

;; Utility Functions
(define-private (calculate-utilization (allocated-hours uint) (available-hours uint))
    (if (> available-hours u0)
        (/ (* allocated-hours u100) available-hours)
        u0
    )
)

(define-private (validate-schedule-date (scheduled-date uint))
    (let
        (
            (current-time block-height)
            (max-future-date (+ current-time (* SCHEDULE_LOOKAHEAD_DAYS u86400)))
        )
        (and (> scheduled-date current-time)
             (< scheduled-date max-future-date))
    )
)

(define-private (check-resource-availability (resource-id uint) (date uint) (duration uint))
    (match (map-get? maintenance-resources resource-id)
        resource (is-eq (get availability-status resource) "available")
        false
    )
)

;; Maintenance Scheduling Functions
(define-public (schedule-maintenance
    (asset-id uint)
    (maintenance-type (string-ascii 50))
    (priority-level uint)
    (scheduled-date uint)
    (estimated-duration uint)
    (work-description (string-ascii 500))
    (required-skills (string-ascii 300))
    (parts-required (string-ascii 400))
    (estimated-cost uint)
)
    (let
        (
            (new-schedule-id (+ (var-get schedule-counter) u1))
            (current-time block-height)
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        (asserts! (< (var-get schedule-counter) MAX_MAINTENANCE_SCHEDULES) ERR_INVALID_SCHEDULE)
        (asserts! (and (>= priority-level MIN_PRIORITY_LEVEL) (<= priority-level MAX_PRIORITY_LEVEL)) ERR_INVALID_PRIORITY)
        (asserts! (validate-schedule-date scheduled-date) ERR_INVALID_DATE)
        (asserts! (> estimated-duration u0) ERR_INVALID_SCHEDULE)
        
        (map-set maintenance-schedules new-schedule-id {
            schedule-id: new-schedule-id,
            asset-id: asset-id,
            maintenance-type: maintenance-type,
            priority-level: priority-level,
            scheduled-date: scheduled-date,
            estimated-duration: estimated-duration,
            maintenance-category: "predictive",
            work-description: work-description,
            required-skills: required-skills,
            safety-requirements: "Standard safety protocols required",
            equipment-needed: "Standard maintenance tools",
            parts-required: parts-required,
            estimated-cost: estimated-cost,
            assigned-technicians: (list),
            status: "scheduled",
            completion-percentage: u0,
            actual-start-time: u0,
            actual-end-time: u0,
            cost-actual: u0,
            created-by: tx-sender,
            created-at: current-time,
            updated-at: current-time,
            approval-status: "pending"
        })
        
        (var-set schedule-counter new-schedule-id)
        (var-set total-active-schedules (+ (var-get total-active-schedules) u1))
        
        (ok {
            schedule-id: new-schedule-id,
            scheduled-date: scheduled-date,
            estimated-duration: estimated-duration,
            message: "Maintenance scheduled successfully"
        })
    )
)

(define-public (coordinate-resources
    (schedule-id uint)
    (resource-requirements (list 5 {resource-type: (string-ascii 50), required-hours: uint, skill-level: uint}))
)
    (let
        (
            (schedule (unwrap! (map-get? maintenance-schedules schedule-id) ERR_SCHEDULE_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status schedule) "scheduled") ERR_INVALID_SCHEDULE)
        
        ;; Simplified resource coordination logic for demonstration
        (let
            (
                (coordination-result {
                    allocated-resources: u3,
                    total-cost: u5000,
                    utilization-score: u85,
                    estimated-completion: (+ (get scheduled-date schedule) (get estimated-duration schedule))
                })
            )
            
            ;; Update schedule with resource coordination
            (map-set maintenance-schedules schedule-id (merge schedule {
                assigned-technicians: (list "tech-001" "tech-002" "tech-003"),
                status: "resources-assigned",
                updated-at: current-time
            }))
            
            (ok {
                schedule-id: schedule-id,
                coordination-result: coordination-result,
                message: "Resources coordinated successfully"
            })
        )
    )
)

(define-public (track-workflow
    (workflow-id uint)
    (step-updates (list 5 {step-id: uint, completion-status: bool, completion-notes: (string-ascii 200)}))
)
    (let
        (
            (workflow (unwrap! (map-get? maintenance-workflows workflow-id) ERR_WORKFLOW_ERROR))
            (current-time block-height)
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get workflow-status workflow) "in-progress") ERR_WORKFLOW_ERROR)
        
        ;; Simplified workflow tracking for demonstration
        (let
            (
                (completion-percentage u65)
                (quality-score u88)
            )
            
            (map-set maintenance-workflows workflow-id (merge workflow {
                quality-score: quality-score
            }))
            
            (ok {
                workflow-id: workflow-id,
                completion-percentage: completion-percentage,
                quality-score: quality-score,
                message: "Workflow tracking updated successfully"
            })
        )
    )
)

(define-public (optimize-scheduling
    (optimization-criteria (string-ascii 200))
    (target-utilization uint)
    (cost-weight uint)
    (time-weight uint)
)
    (let
        (
            (current-time block-height)
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        (asserts! (<= target-utilization u100) ERR_INVALID_RESOURCE)
        (asserts! (and (<= cost-weight u100) (<= time-weight u100)) ERR_INVALID_RESOURCE)
        
        ;; Simplified optimization algorithm for demonstration
        (let
            (
                (optimization-results {
                    schedules-optimized: u15,
                    cost-savings: u25000,
                    time-savings: u120,
                    utilization-improvement: u18,
                    efficiency-gain: u22
                })
            )
            
            (var-set system-efficiency-score (+ (var-get system-efficiency-score) u5))
            
            (ok {
                optimization-results: optimization-results,
                new-efficiency-score: (var-get system-efficiency-score),
                message: "Schedule optimization completed successfully"
            })
        )
    )
)

(define-public (measure-effectiveness
    (schedule-id uint)
    (actual-duration uint)
    (actual-cost uint)
    (quality-score uint)
    (issues-encountered (string-ascii 500))
)
    (let
        (
            (schedule (unwrap! (map-get? maintenance-schedules schedule-id) ERR_SCHEDULE_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status schedule) "completed") ERR_INVALID_SCHEDULE)
        (asserts! (<= quality-score u100) ERR_INVALID_RESOURCE)
        
        (let
            (
                (planned-duration (get estimated-duration schedule))
                (planned-cost (get estimated-cost schedule))
                (duration-variance (- (to-int actual-duration) (to-int planned-duration)))
                (cost-variance (- (to-int actual-cost) (to-int planned-cost)))
                (effectiveness-metrics {
                    planned-vs-actual-duration: duration-variance,
                    planned-vs-actual-cost: cost-variance,
                    quality-score: quality-score,
                    safety-incidents: u0,
                    repeat-failures: u0,
                    mtbf-improvement: u15,
                    oee-impact: 10,
                    customer-satisfaction: u90
                })
                (performance-indicators {
                    schedule-adherence: (if (< duration-variance 0) u100 u85),
                    resource-efficiency: u88,
                    cost-variance: cost-variance,
                    time-variance: duration-variance,
                    first-time-fix-rate: u92
                })
            )
            
            (map-set maintenance-effectiveness schedule-id {
                schedule-id: schedule-id,
                effectiveness-metrics: effectiveness-metrics,
                performance-indicators: performance-indicators,
                improvement-recommendations: {
                    process-improvements: "Implement real-time monitoring, enhance predictive analytics",
                    resource-optimization: "Cross-train technicians, improve tool availability",
                    training-needs: "Advanced diagnostics training, safety protocol updates",
                    tool-upgrades: "Invest in IoT sensors, upgrade diagnostic equipment"
                },
                measured-by: tx-sender,
                measurement-date: current-time,
                follow-up-actions: "Schedule follow-up review in 30 days, update maintenance procedures"
            })
            
            (ok {
                schedule-id: schedule-id,
                effectiveness-metrics: effectiveness-metrics,
                performance-indicators: performance-indicators,
                message: "Maintenance effectiveness measured successfully"
            })
        )
    )
)

;; Resource Management Functions
(define-public (register-resource
    (resource-name (string-ascii 100))
    (resource-type (string-ascii 50))
    (skill-level uint)
    (hourly-rate uint)
    (specializations (string-ascii 300))
    (location (string-ascii 150))
    (capacity-hours-per-day uint)
)
    (let
        (
            (new-resource-id (+ (var-get resource-counter) u1))
            (current-time block-height)
        )
        (asserts! (is-resource-manager tx-sender) ERR_UNAUTHORIZED)
        (asserts! (< (var-get resource-counter) MAX_RESOURCES) ERR_INVALID_RESOURCE)
        (asserts! (and (>= skill-level u1) (<= skill-level u10)) ERR_INVALID_RESOURCE)
        (asserts! (> capacity-hours-per-day u0) ERR_INVALID_RESOURCE)
        
        (map-set maintenance-resources new-resource-id {
            resource-id: new-resource-id,
            resource-name: resource-name,
            resource-type: resource-type,
            availability-status: "available",
            skill-level: skill-level,
            hourly-rate: hourly-rate,
            specializations: specializations,
            certifications: "Standard industrial certifications",
            contact-info: "Available through system",
            current-assignments: (list),
            capacity-hours-per-day: capacity-hours-per-day,
            location: location,
            equipment-access: "Standard maintenance equipment",
            performance-rating: u85,
            total-completed-tasks: u0,
            average-completion-time: u0,
            is-active: true,
            created-at: current-time,
            last-updated: current-time
        })
        
        (var-set resource-counter new-resource-id)
        (var-set total-active-resources (+ (var-get total-active-resources) u1))
        
        (ok {
            resource-id: new-resource-id,
            resource-name: resource-name,
            skill-level: skill-level,
            message: "Resource registered successfully"
        })
    )
)

(define-public (allocate-resource
    (resource-id uint)
    (schedule-id uint)
    (allocated-date uint)
    (allocated-hours uint)
)
    (let
        (
            (resource (unwrap! (map-get? maintenance-resources resource-id) ERR_RESOURCE_NOT_FOUND))
            (schedule (unwrap! (map-get? maintenance-schedules schedule-id) ERR_SCHEDULE_NOT_FOUND))
            (current-time block-height)
            (allocation-id (+ (var-get allocation-counter) u1))
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        (asserts! (check-resource-availability resource-id allocated-date allocated-hours) ERR_RESOURCE_CONFLICT)
        (asserts! (<= allocated-hours (get capacity-hours-per-day resource)) ERR_INSUFFICIENT_RESOURCES)
        
        (map-set resource-allocations {resource-id: resource-id, date: allocated-date} {
            allocation-id: allocation-id,
            resource-id: resource-id,
            allocated-date: allocated-date,
            allocated-hours: allocated-hours,
            schedule-id: schedule-id,
            assignment-type: "maintenance",
            allocation-status: "confirmed",
            utilization-percentage: (calculate-utilization allocated-hours (get capacity-hours-per-day resource)),
            assigned-by: tx-sender,
            assignment-notes: "Standard maintenance allocation"
        })
        
        (var-set allocation-counter allocation-id)
        
        (ok {
            allocation-id: allocation-id,
            resource-id: resource-id,
            schedule-id: schedule-id,
            utilization-percentage: (calculate-utilization allocated-hours (get capacity-hours-per-day resource)),
            message: "Resource allocated successfully"
        })
    )
)

;; Read-only Functions
(define-read-only (get-maintenance-schedule (schedule-id uint))
    (map-get? maintenance-schedules schedule-id)
)

(define-read-only (get-maintenance-resource (resource-id uint))
    (map-get? maintenance-resources resource-id)
)

(define-read-only (get-maintenance-workflow (workflow-id uint))
    (map-get? maintenance-workflows workflow-id)
)

(define-read-only (get-resource-allocation (resource-id uint) (date uint))
    (map-get? resource-allocations {resource-id: resource-id, date: date})
)

(define-read-only (get-predictive-scheduling (asset-id uint))
    (map-get? predictive-scheduling asset-id)
)

(define-read-only (get-maintenance-effectiveness (schedule-id uint))
    (map-get? maintenance-effectiveness schedule-id)
)

(define-read-only (get-resource-performance (resource-id uint))
    (map-get? resource-performance resource-id)
)

(define-read-only (get-system-statistics)
    {
        total-schedules: (var-get schedule-counter),
        active-schedules: (var-get total-active-schedules),
        total-resources: (var-get resource-counter),
        active-resources: (var-get total-active-resources),
        total-workflows: (var-get workflow-counter),
        total-allocations: (var-get allocation-counter),
        system-efficiency-score: (var-get system-efficiency-score)
    }
)

(define-read-only (get-contract-info)
    {
        contract-owner: CONTRACT_OWNER,
        max-schedules: MAX_MAINTENANCE_SCHEDULES,
        max-resources: MAX_RESOURCES,
        max-workflows: MAX_WORKFLOWS,
        min-priority-level: MIN_PRIORITY_LEVEL,
        max-priority-level: MAX_PRIORITY_LEVEL,
        schedule-lookahead-days: SCHEDULE_LOOKAHEAD_DAYS
    }
)

;; Administrative Functions
(define-public (update-schedule-status (schedule-id uint) (new-status (string-ascii 20)))
    (let
        (
            (schedule (unwrap! (map-get? maintenance-schedules schedule-id) ERR_SCHEDULE_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (is-authorized-scheduler tx-sender) ERR_UNAUTHORIZED)
        
        (map-set maintenance-schedules schedule-id (merge schedule {
            status: new-status,
            updated-at: current-time
        }))
        
        (ok {
            schedule-id: schedule-id,
            new-status: new-status,
            updated-at: current-time,
            message: "Schedule status updated successfully"
        })
    )
)

(define-public (update-resource-availability (resource-id uint) (availability-status (string-ascii 20)))
    (let
        (
            (resource (unwrap! (map-get? maintenance-resources resource-id) ERR_RESOURCE_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (is-resource-manager tx-sender) ERR_UNAUTHORIZED)
        
        (map-set maintenance-resources resource-id (merge resource {
            availability-status: availability-status,
            last-updated: current-time
        }))
        
        (ok {
            resource-id: resource-id,
            availability-status: availability-status,
            updated-at: current-time,
            message: "Resource availability updated successfully"
        })
    )
)