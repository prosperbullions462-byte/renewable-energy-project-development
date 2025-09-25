(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-already-exists (err u104))

(define-map site-assessments
  { site-id: uint }
  {
    developer: principal,
    location: (string-ascii 100),
    energy-type: (string-ascii 30),
    capacity-mw: uint,
    assessment-score: uint,
    status: (string-ascii 20),
    assessment-date: uint
  }
)

(define-map permits
  { permit-id: uint }
  {
    site-id: uint,
    permit-type: (string-ascii 50),
    issuing-authority: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    status: (string-ascii 20)
  }
)

(define-map financing-arrangements
  { financing-id: uint }
  {
    site-id: uint,
    funding-amount: uint,
    funding-source: (string-ascii 100),
    interest-rate: uint,
    term-months: uint,
    approved: bool,
    arrangement-date: uint
  }
)

(define-map construction-projects
  { project-id: uint }
  {
    site-id: uint,
    contractor: (string-ascii 100),
    start-date: uint,
    planned-completion: uint,
    actual-completion: (optional uint),
    budget: uint,
    status: (string-ascii 20)
  }
)

(define-data-var next-site-id uint u1)
(define-data-var next-permit-id uint u1)
(define-data-var next-financing-id uint u1)
(define-data-var next-project-id uint u1)

(define-public (register-site (location (string-ascii 100)) (energy-type (string-ascii 30)) (capacity-mw uint))
  (let ((site-id (var-get next-site-id)))
    (begin
      (map-set site-assessments
        { site-id: site-id }
        {
          developer: tx-sender,
          location: location,
          energy-type: energy-type,
          capacity-mw: capacity-mw,
          assessment-score: u0,
          status: "registered",
          assessment-date: stacks-block-height
        }
      )
      (var-set next-site-id (+ site-id u1))
      (ok site-id)
    )
  )
)

(define-public (complete-site-assessment (site-id uint) (assessment-score uint))
  (if (is-eq tx-sender contract-owner)
    (let ((site (map-get? site-assessments { site-id: site-id })))
      (match site
        site-data
        (begin
          (map-set site-assessments
            { site-id: site-id }
            (merge site-data {
              assessment-score: assessment-score,
              status: (if (>= assessment-score u70) "viable" "not-viable")
            })
          )
          (ok true)
        )
        err-not-found
      )
    )
    err-owner-only
  )
)

(define-public (issue-permit (site-id uint) (permit-type (string-ascii 50)) (issuing-authority (string-ascii 100)) (validity-months uint))
  (if (is-eq tx-sender contract-owner)
    (let 
      (
        (permit-id (var-get next-permit-id))
        (issue-date stacks-block-height)
        (expiry-date (+ stacks-block-height (* validity-months u144)))
      )
      (begin
        (map-set permits
          { permit-id: permit-id }
          {
            site-id: site-id,
            permit-type: permit-type,
            issuing-authority: issuing-authority,
            issue-date: issue-date,
            expiry-date: expiry-date,
            status: "active"
          }
        )
        (var-set next-permit-id (+ permit-id u1))
        (ok permit-id)
      )
    )
    err-owner-only
  )
)

(define-public (arrange-financing (site-id uint) (funding-amount uint) (funding-source (string-ascii 100)) (interest-rate uint) (term-months uint))
  (let ((financing-id (var-get next-financing-id)))
    (begin
      (map-set financing-arrangements
        { financing-id: financing-id }
        {
          site-id: site-id,
          funding-amount: funding-amount,
          funding-source: funding-source,
          interest-rate: interest-rate,
          term-months: term-months,
          approved: false,
          arrangement-date: stacks-block-height
        }
      )
      (var-set next-financing-id (+ financing-id u1))
      (ok financing-id)
    )
  )
)

(define-public (approve-financing (financing-id uint))
  (if (is-eq tx-sender contract-owner)
    (let ((financing (map-get? financing-arrangements { financing-id: financing-id })))
      (match financing
        financing-data
        (begin
          (map-set financing-arrangements
            { financing-id: financing-id }
            (merge financing-data { approved: true })
          )
          (ok true)
        )
        err-not-found
      )
    )
    err-owner-only
  )
)

(define-public (start-construction (site-id uint) (contractor (string-ascii 100)) (planned-duration-months uint) (budget uint))
  (let 
    (
      (project-id (var-get next-project-id))
      (start-date stacks-block-height)
      (planned-completion (+ stacks-block-height (* planned-duration-months u144)))
    )
    (begin
      (map-set construction-projects
        { project-id: project-id }
        {
          site-id: site-id,
          contractor: contractor,
          start-date: start-date,
          planned-completion: planned-completion,
          actual-completion: none,
          budget: budget,
          status: "in-progress"
        }
      )
      (var-set next-project-id (+ project-id u1))
      (ok project-id)
    )
  )
)

(define-public (complete-construction (project-id uint))
  (let ((project (map-get? construction-projects { project-id: project-id })))
    (match project
      project-data
      (if (is-eq tx-sender contract-owner)
        (begin
          (map-set construction-projects
            { project-id: project-id }
            (merge project-data {
              actual-completion: (some stacks-block-height),
              status: "completed"
            })
          )
          (ok true)
        )
        err-owner-only
      )
      err-not-found
    )
  )
)

(define-read-only (get-site-assessment (site-id uint))
  (map-get? site-assessments { site-id: site-id })
)

(define-read-only (get-permit (permit-id uint))
  (map-get? permits { permit-id: permit-id })
)

(define-read-only (get-financing (financing-id uint))
  (map-get? financing-arrangements { financing-id: financing-id })
)

(define-read-only (get-construction-project (project-id uint))
  (map-get? construction-projects { project-id: project-id })
)

