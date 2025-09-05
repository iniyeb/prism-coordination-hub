;; Prism Coordination Hub

;; Core response codes for operational states
(define-constant RESOURCE-NOT-FOUND (err u404))
(define-constant NAME-VALIDATION-ERROR (err u410))
(define-constant LOCATION-VALIDATION-ERROR (err u411))
(define-constant BIO-VALIDATION-ERROR (err u412))
(define-constant PROJECT-VALIDATION-ERROR (err u413))
(define-constant EMPTY-DATA-ERROR (err u414))
(define-constant DUPLICATE-RESOURCE-ERROR (err u409))

;; Professional profile registry mapping
(define-map professional-registry
    principal
    {
        display-name: (string-ascii 100),
        skill-set: (list 10 (string-ascii 50)),
        location-info: (string-ascii 100),
        profile-description: (string-ascii 500)
    }
)

;; Corporate entity mapping structure
(define-map corporate-registry
    principal
    {
        company-name: (string-ascii 100),
        industry-type: (string-ascii 50),
        location-info: (string-ascii 100)
    }
)

;; Project listing registry mapping
(define-map project-registry
    principal
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        creator: principal,
        location-info: (string-ascii 100),
        required-skills: (list 10 (string-ascii 50))
    }
)

;; Query function for project information retrieval
(define-read-only (get-project-info (project-id principal))
    (match (map-get? project-registry project-id)
        project-data (ok project-data)
        RESOURCE-NOT-FOUND
    )
)

;; Function to register new professional profile
(define-public (register-professional-profile
    (display-name (string-ascii 100))
    (skill-set (list 10 (string-ascii 50)))
    (location-info (string-ascii 100))
    (profile-description (string-ascii 500)))
    (let
        (
            (caller-address tx-sender)
            (current-profile (map-get? professional-registry caller-address))
        )
        (if (is-none current-profile)
            (begin
                (if (or (is-eq display-name "")
                        (is-eq location-info "")
                        (is-eq (len skill-set) u0)
                        (is-eq profile-description ""))
                    (err BIO-VALIDATION-ERROR)
                    (begin
                        (map-set professional-registry caller-address
                            {
                                display-name: display-name,
                                skill-set: skill-set,
                                location-info: location-info,
                                profile-description: profile-description
                            }
                        )
                        (ok "Professional profile registered successfully.")
                    )
                )
            )
            (err DUPLICATE-RESOURCE-ERROR)
        )
    )
)

;; Function to modify existing professional profile
(define-public (modify-professional-profile
    (display-name (string-ascii 100))
    (skill-set (list 10 (string-ascii 50)))
    (location-info (string-ascii 100))
    (profile-description (string-ascii 500)))
    (let
        (
            (caller-address tx-sender)
            (current-profile (map-get? professional-registry caller-address))
        )
        (if (is-some current-profile)
            (begin
                (if (or (is-eq display-name "")
                        (is-eq location-info "")
                        (is-eq (len skill-set) u0)
                        (is-eq profile-description ""))
                    (err BIO-VALIDATION-ERROR)
                    (begin
                        (map-set professional-registry caller-address
                            {
                                display-name: display-name,
                                skill-set: skill-set,
                                location-info: location-info,
                                profile-description: profile-description
                            }
                        )
                        (ok "Professional profile updated successfully.")
                    )
                )
            )
            (err RESOURCE-NOT-FOUND)
        )
    )
)

;; Function to remove professional profile from registry
(define-public (remove-professional-profile)
    (let
        (
            (caller-address tx-sender)
            (current-profile (map-get? professional-registry caller-address))
        )
        (if (is-some current-profile)
            (begin
                (map-delete professional-registry caller-address)
                (ok "Professional profile removed successfully.")
            )
            (err RESOURCE-NOT-FOUND)
        )
    )
)

;; Function to register new corporate entity
(define-public (register-corporate-entity
    (company-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-info (string-ascii 100)))
    (let
        (
            (caller-address tx-sender)
            (current-entity (map-get? corporate-registry caller-address))
        )
        (if (is-none current-entity)
            (begin
                (if (or (is-eq company-name "")
                        (is-eq industry-type "")
                        (is-eq location-info ""))
                    (err LOCATION-VALIDATION-ERROR)
                    (begin
                        (map-set corporate-registry caller-address
                            {
                                company-name: company-name,
                                industry-type: industry-type,
                                location-info: location-info
                            }
                        )
                        (ok "Corporate entity registered successfully.")
                    )
                )
            )
            (err DUPLICATE-RESOURCE-ERROR)
        )
    )
)

;; Function to modify existing corporate entity
(define-public (modify-corporate-entity
    (company-name (string-ascii 100))
    (industry-type (string-ascii 50))
    (location-info (string-ascii 100)))
    (let
        (
            (caller-address tx-sender)
            (current-entity (map-get? corporate-registry caller-address))
        )
        (if (is-some current-entity)
            (begin
                (if (or (is-eq company-name "")
                        (is-eq industry-type "")
                        (is-eq location-info ""))
                    (err LOCATION-VALIDATION-ERROR)
                    (begin
                        (map-set corporate-registry caller-address
                            {
                                company-name: company-name,
                                industry-type: industry-type,
                                location-info: location-info
                            }
                        )
                        (ok "Corporate entity updated successfully.")
                    )
                )
            )
            (err RESOURCE-NOT-FOUND)
        )
    )
)

;; Function to remove corporate entity from registry
(define-public (remove-corporate-entity)
    (let
        (
            (caller-address tx-sender)
            (current-entity (map-get? corporate-registry caller-address))
        )
        (if (is-some current-entity)
            (begin
                (map-delete corporate-registry caller-address)
                (ok "Corporate entity removed successfully.")
            )
            (err RESOURCE-NOT-FOUND)
        )
    )
)

;; Function to create new project listing
(define-public (create-project-listing
    (title (string-ascii 100))
    (description (string-ascii 500))
    (location-info (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-address tx-sender)
            (existing-project (map-get? project-registry caller-address))
        )
        (if (is-none existing-project)
            (begin
                (if (or (is-eq title "")
                        (is-eq description "")
                        (is-eq location-info "")
                        (is-eq (len required-skills) u0))
                    (err PROJECT-VALIDATION-ERROR)
                    (begin
                        (map-set project-registry caller-address
                            {
                                title: title,
                                description: description,
                                creator: caller-address,
                                location-info: location-info,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project listing created successfully.")
                    )
                )
            )
            (err DUPLICATE-RESOURCE-ERROR)
        )
    )
)

;; Function to modify existing project listing
(define-public (modify-project-listing
    (title (string-ascii 100))
    (description (string-ascii 500))
    (location-info (string-ascii 100))
    (required-skills (list 10 (string-ascii 50))))
    (let
        (
            (caller-address tx-sender)
            (existing-project (map-get? project-registry caller-address))
        )
        (if (is-some existing-project)
            (begin
                (if (or (is-eq title "")
                        (is-eq description "")
                        (is-eq location-info "")
                        (is-eq (len required-skills) u0))
                    (err PROJECT-VALIDATION-ERROR)
                    (begin
                        (map-set project-registry caller-address
                            {
                                title: title,
                                description: description,
                                creator: caller-address,
                                location-info: location-info,
                                required-skills: required-skills
                            }
                        )
                        (ok "Project listing updated successfully.")
                    )
                )
            )
            (err RESOURCE-NOT-FOUND)
        )
    )
)

;; Function to remove project listing from registry
(define-public (remove-project-listing)
    (let
        (
            (caller-address tx-sender)
            (existing-project (map-get? project-registry caller-address))
        )
        (if (is-some existing-project)
            (begin
                (map-delete project-registry caller-address)
                (ok "Project listing removed successfully.")
            )
            (err RESOURCE-NOT-FOUND)
        )
    )
)

