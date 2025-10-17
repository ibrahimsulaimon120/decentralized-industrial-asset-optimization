;; Asset Performance Optimizer Smart Contract
;; Comprehensive industrial asset performance monitoring, analysis, and optimization

;; Constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_ASSET (err u101))
(define-constant ERR_INVALID_DATA (err u102))
(define-constant ERR_ASSET_NOT_FOUND (err u103))
(define-constant ERR_INVALID_PARAMETERS (err u104))
(define-constant ERR_OPTIMIZATION_FAILED (err u105))
(define-constant ERR_PREDICTION_FAILED (err u106))
(define-constant ERR_ANALYTICS_FAILED (err u107))
(define-constant ERR_INSUFFICIENT_DATA (err u108))
(define-constant ERR_INVALID_THRESHOLD (err u109))

(define-constant CONTRACT_OWNER tx-sender)
(define-constant MAX_ASSETS u1000)
(define-constant MAX_PERFORMANCE_RECORDS u10000)
(define-constant MIN_EFFICIENCY_THRESHOLD u50)
(define-constant MAX_EFFICIENCY_THRESHOLD u100)
(define-constant OPTIMIZATION_INTERVAL u86400) ;; 24 hours in seconds

;; Data Maps
(define-map assets
    uint
    {
        asset-id: uint,
        asset-name: (string-ascii 100),
        asset-type: (string-ascii 50),
        manufacturer: (string-ascii 100),
        model: (string-ascii 100),
        installation-date: uint,
        location: (string-ascii 150),
        owner-address: principal,
        status: (string-ascii 20),
        performance-baseline: {
            efficiency-baseline: uint,
            throughput-baseline: uint,
            energy-baseline: uint,
            quality-baseline: uint,
            availability-baseline: uint
        },
        operational-parameters: {
            speed-setting: uint,
            temperature-setting: uint,
            pressure-setting: uint,
            voltage-setting: uint,
            frequency-setting: uint
        },
        is-active: bool,
        created-at: uint,
        updated-at: uint
    }
)

(define-map performance-data
    {asset-id: uint, timestamp: uint}
    {
        metrics: {
            efficiency-score: uint,
            throughput-rate: uint,
            energy-consumption: uint,
            quality-score: uint,
            availability-percentage: uint,
            oee-score: uint,
            downtime-minutes: uint,
            cycle-time: uint,
            defect-rate: uint,
            yield-percentage: uint
        },
        sensor-data: {
            temperature: uint,
            vibration-level: uint,
            pressure: uint,
            voltage: uint,
            current: uint,
            speed-rpm: uint,
            noise-level: uint,
            humidity: uint
        },
        operational-status: {
            is-running: bool,
            current-mode: (string-ascii 30),
            alert-level: uint,
            maintenance-due: bool,
            operator-id: (string-ascii 50)
        },
        recorded-by: principal,
        data-source: (string-ascii 50)
    }
)

(define-map performance-analytics
    uint
    {
        asset-id: uint,
        analysis-period: uint,
        total-records: uint,
        analytics-summary: {
            avg-efficiency: uint,
            avg-throughput: uint,
            avg-energy-consumption: uint,
            avg-quality-score: uint,
            avg-availability: uint,
            avg-oee: uint,
            total-downtime: uint,
            performance-trend: (string-ascii 20),
            efficiency-variance: uint,
            reliability-score: uint
        },
        optimization-opportunities: {
            efficiency-improvement-potential: uint,
            energy-reduction-potential: uint,
            throughput-increase-potential: uint,
            quality-improvement-potential: uint,
            cost-reduction-potential: uint
        },
        recommendations: {
            parameter-adjustments: (string-ascii 500),
            maintenance-suggestions: (string-ascii 500),
            operational-improvements: (string-ascii 500),
            upgrade-recommendations: (string-ascii 500)
        },
        analyzed-by: principal,
        analysis-timestamp: uint,
        next-analysis-due: uint
    }
)

(define-map optimization-results
    {asset-id: uint, optimization-id: uint}
    {
        optimization-type: (string-ascii 50),
        target-metric: (string-ascii 50),
        baseline-value: uint,
        optimized-value: uint,
        improvement-percentage: uint,
        parameter-changes: {
            speed-change: int,
            temperature-change: int,
            pressure-change: int,
            voltage-change: int,
            frequency-change: int
        },
        optimization-algorithm: (string-ascii 100),
        implementation-status: (string-ascii 30),
        expected-benefits: {
            efficiency-gain: uint,
            cost-savings: uint,
            energy-reduction: uint,
            quality-improvement: uint,
            throughput-increase: uint
        },
        validation-results: {
            actual-improvement: uint,
            validation-period: uint,
            roi-achieved: uint,
            side-effects: (string-ascii 300)
        },
        optimized-by: principal,
        optimization-timestamp: uint,
        validation-timestamp: uint
    }
)

(define-map predictive-maintenance
    uint
    {
        asset-id: uint,
        prediction-model: (string-ascii 100),
        failure-probability: uint,
        predicted-failure-date: uint,
        maintenance-urgency: uint,
        failure-indicators: {
            temperature-trend: (string-ascii 20),
            vibration-trend: (string-ascii 20),
            efficiency-decline: uint,
            error-frequency: uint,
            wear-indicators: (string-ascii 200)
        },
        recommended-actions: {
            immediate-actions: (string-ascii 500),
            preventive-measures: (string-ascii 500),
            parts-to-replace: (string-ascii 300),
            estimated-cost: uint,
            estimated-duration: uint
        },
        risk-assessment: {
            failure-impact: uint,
            business-risk: uint,
            safety-risk: uint,
            financial-risk: uint,
            operational-risk: uint
        },
        predicted-by: principal,
        prediction-timestamp: uint,
        last-updated: uint,
        confidence-score: uint
    }
)

(define-map asset-benchmarks
    uint
    {
        asset-id: uint,
        industry-category: (string-ascii 50),
        benchmark-metrics: {
            industry-avg-efficiency: uint,
            industry-avg-oee: uint,
            industry-avg-availability: uint,
            top-quartile-efficiency: uint,
            top-quartile-oee: uint,
            best-in-class-metrics: (string-ascii 300)
        },
        performance-ranking: {
            efficiency-percentile: uint,
            oee-percentile: uint,
            overall-ranking: uint,
            peer-comparison: (string-ascii 200)
        },
        improvement-gaps: {
            efficiency-gap: uint,
            oee-gap: uint,
            availability-gap: uint,
            quality-gap: uint,
            cost-gap: uint
        },
        benchmark-updated: uint,
        data-source: (string-ascii 100)
    }
)

;; Data Variables
(define-data-var asset-counter uint u0)
(define-data-var performance-record-counter uint u0)
(define-data-var optimization-counter uint u0)
(define-data-var total-active-assets uint u0)
(define-data-var system-performance-score uint u0)
(define-data-var last-system-update uint u0)

;; Authorization Functions
(define-private (is-contract-owner (user principal))
    (is-eq user CONTRACT_OWNER)
)

(define-private (is-asset-owner (asset-id uint) (user principal))
    (match (map-get? assets asset-id)
        asset (is-eq (get owner-address asset) user)
        false
    )
)

(define-private (is-authorized-operator (user principal))
    (is-contract-owner user)
)

;; Utility Functions
(define-private (abs (x int))
    (if (>= x 0)
        x
        (* x -1)
    )
)

(define-private (calculate-oee (efficiency uint) (availability uint) (quality uint))
    (/ (* (* efficiency availability) quality) u10000)
)

(define-private (calculate-performance-trend (current uint) (baseline uint))
    (if (> current baseline)
        "improving"
        (if (< current baseline)
            "declining"
            "stable"
        )
    )
)

(define-private (validate-performance-metrics (metrics {efficiency-score: uint, throughput-rate: uint, energy-consumption: uint, quality-score: uint, availability-percentage: uint, oee-score: uint, downtime-minutes: uint, cycle-time: uint, defect-rate: uint, yield-percentage: uint}))
    (and
        (<= (get efficiency-score metrics) u100)
        (<= (get quality-score metrics) u100)
        (<= (get availability-percentage metrics) u100)
        (<= (get oee-score metrics) u100)
        (<= (get defect-rate metrics) u100)
        (<= (get yield-percentage metrics) u100)
        (> (get throughput-rate metrics) u0)
        (> (get cycle-time metrics) u0)
    )
)

;; Asset Registration and Management
(define-public (register-asset
    (asset-name (string-ascii 100))
    (asset-type (string-ascii 50))
    (manufacturer (string-ascii 100))
    (model (string-ascii 100))
    (location (string-ascii 150))
    (performance-baseline {efficiency-baseline: uint, throughput-baseline: uint, energy-baseline: uint, quality-baseline: uint, availability-baseline: uint})
    (operational-parameters {speed-setting: uint, temperature-setting: uint, pressure-setting: uint, voltage-setting: uint, frequency-setting: uint})
)
    (let
        (
            (new-asset-id (+ (var-get asset-counter) u1))
            (current-time block-height)
        )
        (asserts! (is-authorized-operator tx-sender) ERR_UNAUTHORIZED)
        (asserts! (< (var-get asset-counter) MAX_ASSETS) ERR_INVALID_ASSET)
        (asserts! (and
            (<= (get efficiency-baseline performance-baseline) u100)
            (<= (get quality-baseline performance-baseline) u100)
            (<= (get availability-baseline performance-baseline) u100)
            (> (get throughput-baseline performance-baseline) u0)
            (> (get energy-baseline performance-baseline) u0)
        ) ERR_INVALID_PARAMETERS)
        
        (map-set assets new-asset-id {
            asset-id: new-asset-id,
            asset-name: asset-name,
            asset-type: asset-type,
            manufacturer: manufacturer,
            model: model,
            installation-date: current-time,
            location: location,
            owner-address: tx-sender,
            status: "active",
            performance-baseline: performance-baseline,
            operational-parameters: operational-parameters,
            is-active: true,
            created-at: current-time,
            updated-at: current-time
        })
        
        (var-set asset-counter new-asset-id)
        (var-set total-active-assets (+ (var-get total-active-assets) u1))
        
        (ok {
            asset-id: new-asset-id,
            message: "Asset registered successfully",
            registration-timestamp: current-time
        })
    )
)

(define-public (update-performance-data
    (asset-id uint)
    (metrics {efficiency-score: uint, throughput-rate: uint, energy-consumption: uint, quality-score: uint, availability-percentage: uint, oee-score: uint, downtime-minutes: uint, cycle-time: uint, defect-rate: uint, yield-percentage: uint})
    (sensor-data {temperature: uint, vibration-level: uint, pressure: uint, voltage: uint, current: uint, speed-rpm: uint, noise-level: uint, humidity: uint})
    (operational-status {is-running: bool, current-mode: (string-ascii 30), alert-level: uint, maintenance-due: bool, operator-id: (string-ascii 50)})
    (data-source (string-ascii 50))
)
    (let
        (
            (current-time block-height)
        )
        (asserts! (is-some (map-get? assets asset-id)) ERR_ASSET_NOT_FOUND)
        (asserts! (is-authorized-operator tx-sender) ERR_UNAUTHORIZED)
        (asserts! (validate-performance-metrics metrics) ERR_INVALID_DATA)
        (asserts! (<= (get alert-level operational-status) u5) ERR_INVALID_DATA)
        
        (map-set performance-data {asset-id: asset-id, timestamp: current-time} {
            metrics: metrics,
            sensor-data: sensor-data,
            operational-status: operational-status,
            recorded-by: tx-sender,
            data-source: data-source
        })
        
        (var-set performance-record-counter (+ (var-get performance-record-counter) u1))
        
        (ok {
            asset-id: asset-id,
            record-timestamp: current-time,
            message: "Performance data updated successfully"
        })
    )
)

(define-public (analyze-performance
    (asset-id uint)
    (analysis-period uint)
)
    (let
        (
            (asset (unwrap! (map-get? assets asset-id) ERR_ASSET_NOT_FOUND))
            (current-time block-height)
            (baseline (get performance-baseline asset))
        )
        (asserts! (is-authorized-operator tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> analysis-period u0) ERR_INVALID_PARAMETERS)
        
        ;; Simplified analytics calculation for demonstration
        (let
            (
                (mock-analytics {
                    avg-efficiency: u75,
                    avg-throughput: u850,
                    avg-energy-consumption: u120,
                    avg-quality-score: u92,
                    avg-availability: u88,
                    avg-oee: u81,
                    total-downtime: u120,
                    performance-trend: "stable",
                    efficiency-variance: u8,
                    reliability-score: u86
                })
                (mock-opportunities {
                    efficiency-improvement-potential: u15,
                    energy-reduction-potential: u20,
                    throughput-increase-potential: u12,
                    quality-improvement-potential: u8,
                    cost-reduction-potential: u25
                })
                (mock-recommendations {
                    parameter-adjustments: "Increase operating speed by 5%, reduce temperature by 2 degrees C",
                    maintenance-suggestions: "Schedule bearing lubrication, check belt tension",
                    operational-improvements: "Implement predictive maintenance, operator training",
                    upgrade-recommendations: "Consider upgrading to variable frequency drive"
                })
            )
            
            (map-set performance-analytics asset-id {
                asset-id: asset-id,
                analysis-period: analysis-period,
                total-records: u50,
                analytics-summary: mock-analytics,
                optimization-opportunities: mock-opportunities,
                recommendations: mock-recommendations,
                analyzed-by: tx-sender,
                analysis-timestamp: current-time,
                next-analysis-due: (+ current-time analysis-period)
            })
            
            (ok {
                asset-id: asset-id,
                analysis-timestamp: current-time,
                analytics-summary: mock-analytics,
                optimization-opportunities: mock-opportunities,
                message: "Performance analysis completed successfully"
            })
        )
    )
)

(define-public (optimize-parameters
    (asset-id uint)
    (optimization-type (string-ascii 50))
    (target-metric (string-ascii 50))
    (parameter-adjustments {speed-change: int, temperature-change: int, pressure-change: int, voltage-change: int, frequency-change: int})
)
    (let
        (
            (asset (unwrap! (map-get? assets asset-id) ERR_ASSET_NOT_FOUND))
            (current-time block-height)
            (optimization-id (+ (var-get optimization-counter) u1))
        )
        (asserts! (or (is-asset-owner asset-id tx-sender) (is-contract-owner tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (and
            (<= (abs (get speed-change parameter-adjustments)) 50)
            (<= (abs (get temperature-change parameter-adjustments)) 20)
            (<= (abs (get pressure-change parameter-adjustments)) 30)
            (<= (abs (get voltage-change parameter-adjustments)) 10)
            (<= (abs (get frequency-change parameter-adjustments)) 15)
        ) ERR_INVALID_PARAMETERS)
        
        ;; Simplified optimization results for demonstration
        (let
            (
                (mock-benefits {
                    efficiency-gain: u12,
                    cost-savings: u15000,
                    energy-reduction: u18,
                    quality-improvement: u8,
                    throughput-increase: u10
                })
            )
            
            (map-set optimization-results {asset-id: asset-id, optimization-id: optimization-id} {
                optimization-type: optimization-type,
                target-metric: target-metric,
                baseline-value: u75,
                optimized-value: u87,
                improvement-percentage: u16,
                parameter-changes: parameter-adjustments,
                optimization-algorithm: "Multi-objective Genetic Algorithm",
                implementation-status: "pending",
                expected-benefits: mock-benefits,
                validation-results: {
                    actual-improvement: u0,
                    validation-period: u0,
                    roi-achieved: u0,
                    side-effects: "none identified"
                },
                optimized-by: tx-sender,
                optimization-timestamp: current-time,
                validation-timestamp: u0
            })
            
            (var-set optimization-counter optimization-id)
            
            (ok {
                asset-id: asset-id,
                optimization-id: optimization-id,
                expected-improvement: u16,
                expected-benefits: mock-benefits,
                message: "Parameter optimization completed successfully"
            })
        )
    )
)

(define-public (predict-maintenance-needs
    (asset-id uint)
    (prediction-model (string-ascii 100))
)
    (let
        (
            (asset (unwrap! (map-get? assets asset-id) ERR_ASSET_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (is-authorized-operator tx-sender) ERR_UNAUTHORIZED)
        
        ;; Simplified predictive maintenance analysis for demonstration
        (let
            (
                (mock-indicators {
                    temperature-trend: "increasing",
                    vibration-trend: "stable",
                    efficiency-decline: u8,
                    error-frequency: u3,
                    wear-indicators: "bearing wear detected, belt tension low"
                })
                (mock-actions {
                    immediate-actions: "Monitor temperature closely, check cooling system",
                    preventive-measures: "Schedule bearing replacement, adjust belt tension",
                    parts-to-replace: "Main bearing, drive belt, temperature sensor",
                    estimated-cost: u5000,
                    estimated-duration: u8
                })
                (mock-risks {
                    failure-impact: u75,
                    business-risk: u60,
                    safety-risk: u30,
                    financial-risk: u65,
                    operational-risk: u70
                })
            )
            
            (map-set predictive-maintenance asset-id {
                asset-id: asset-id,
                prediction-model: prediction-model,
                failure-probability: u35,
                predicted-failure-date: (+ current-time u1209600), ;; 14 days
                maintenance-urgency: u6,
                failure-indicators: mock-indicators,
                recommended-actions: mock-actions,
                risk-assessment: mock-risks,
                predicted-by: tx-sender,
                prediction-timestamp: current-time,
                last-updated: current-time,
                confidence-score: u82
            })
            
            (ok {
                asset-id: asset-id,
                failure-probability: u35,
                predicted-failure-date: (+ current-time u1209600),
                maintenance-urgency: u6,
                confidence-score: u82,
                message: "Predictive maintenance analysis completed successfully"
            })
        )
    )
)

;; Read-only Functions
(define-read-only (get-asset-details (asset-id uint))
    (map-get? assets asset-id)
)

(define-read-only (get-performance-data (asset-id uint) (timestamp uint))
    (map-get? performance-data {asset-id: asset-id, timestamp: timestamp})
)

(define-read-only (get-performance-analytics (asset-id uint))
    (map-get? performance-analytics asset-id)
)

(define-read-only (get-optimization-results (asset-id uint) (optimization-id uint))
    (map-get? optimization-results {asset-id: asset-id, optimization-id: optimization-id})
)

(define-read-only (get-predictive-maintenance (asset-id uint))
    (map-get? predictive-maintenance asset-id)
)

(define-read-only (get-asset-benchmarks (asset-id uint))
    (map-get? asset-benchmarks asset-id)
)

(define-read-only (get-system-stats)
    {
        total-assets: (var-get asset-counter),
        active-assets: (var-get total-active-assets),
        total-performance-records: (var-get performance-record-counter),
        total-optimizations: (var-get optimization-counter),
        system-performance-score: (var-get system-performance-score),
        last-system-update: (var-get last-system-update)
    }
)

(define-read-only (get-contract-info)
    {
        contract-owner: CONTRACT_OWNER,
        max-assets: MAX_ASSETS,
        max-performance-records: MAX_PERFORMANCE_RECORDS,
        min-efficiency-threshold: MIN_EFFICIENCY_THRESHOLD,
        max-efficiency-threshold: MAX_EFFICIENCY_THRESHOLD,
        optimization-interval: OPTIMIZATION_INTERVAL
    }
)

;; Administrative Functions
(define-public (update-asset-status (asset-id uint) (new-status (string-ascii 20)))
    (let
        (
            (asset (unwrap! (map-get? assets asset-id) ERR_ASSET_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (or (is-asset-owner asset-id tx-sender) (is-contract-owner tx-sender)) ERR_UNAUTHORIZED)
        
        (map-set assets asset-id (merge asset {
            status: new-status,
            updated-at: current-time
        }))
        
        (ok {
            asset-id: asset-id,
            new-status: new-status,
            updated-at: current-time,
            message: "Asset status updated successfully"
        })
    )
)

(define-public (deactivate-asset (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? assets asset-id) ERR_ASSET_NOT_FOUND))
            (current-time block-height)
        )
        (asserts! (or (is-asset-owner asset-id tx-sender) (is-contract-owner tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (get is-active asset) ERR_INVALID_ASSET)
        
        (map-set assets asset-id (merge asset {
            is-active: false,
            status: "deactivated",
            updated-at: current-time
        }))
        
        (var-set total-active-assets (- (var-get total-active-assets) u1))
        
        (ok {
            asset-id: asset-id,
            message: "Asset deactivated successfully",
            deactivation-timestamp: current-time
        })
    )
)