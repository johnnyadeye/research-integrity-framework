;; research-integrity-framework
;; Built for next-generation decentralized academic ecosystems

;; System-level Error Code Definitions
(define-constant VAULT_OWNER tx-sender)
(define-constant ERR_PERMISSION_DENIED (err u405))
(define-constant ERR_TITLE_VALIDATION_FAILED (err u403))
(define-constant ERR_DOCUMENT_SIZE_INVALID (err u404))
(define-constant ERR_USER_NOT_AUTHORIZED (err u400))
(define-constant ERR_DOCUMENT_NOT_FOUND (err u401))
(define-constant ERR_DUPLICATE_DOCUMENT (err u402))

;; Global Document Counter State
(define-data-var global-document-counter uint u0)

;; Core Document Storage Infrastructure
(define-map quantum-document-registry
  { document-identifier: uint }
  {
    document-heading: (string-ascii 80),
    original-contributor: principal,
    content-byte-size: uint,
    registration-height: uint,
    research-summary: (string-ascii 256),
    classification-tags: (list 8 (string-ascii 40))
  }
)

;; Document Access Control Matrix
(define-map researcher-permissions
  { document-identifier: uint, academic-user: principal }
  { access-granted: bool }
)

;; Utility Functions for Data Integrity Verification

(define-private (document-registered-check (doc-id uint))
  (is-some (map-get? quantum-document-registry { document-identifier: doc-id }))
)

(define-private (validate-single-tag (tag (string-ascii 40)))
  (and 
    (> (len tag) u0)
    (< (len tag) u41)
  )
)

(define-private (validate-tag-collection (tag-list (list 8 (string-ascii 40))))
  (and
    (> (len tag-list) u0)
    (<= (len tag-list) u8)
    (is-eq (len (filter validate-single-tag tag-list)) (len tag-list))
  )
)

(define-private (verify-document-ownership (doc-id uint) (claimant principal))
  (match (map-get? quantum-document-registry { document-identifier: doc-id })
    document-record (is-eq (get original-contributor document-record) claimant)
    false
  )
)

(define-private (extract-document-size (doc-id uint))
  (default-to u0 
    (get content-byte-size 
      (map-get? quantum-document-registry { document-identifier: doc-id })
    )
  )
)

;; Primary Document Registration Protocol
(define-public (initialize-document-record (heading (string-ascii 80)) (byte-size uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (let
    (
      (new-document-id (+ (var-get global-document-counter) u1))
    )
    ;; Comprehensive input validation protocol
    (asserts! (> (len heading) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len heading) u81) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (> byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (> (len summary) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len summary) u257) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (validate-tag-collection tags) ERR_TITLE_VALIDATION_FAILED)

    ;; Register document in quantum vault system
    (map-insert quantum-document-registry
      { document-identifier: new-document-id }
      {
        document-heading: heading,
        original-contributor: tx-sender,
        content-byte-size: byte-size,
        registration-height: block-height,
        research-summary: summary,
        classification-tags: tags
      }
    )

    ;; Establish contributor access privileges
    (map-insert researcher-permissions
      { document-identifier: new-document-id, academic-user: tx-sender }
      { access-granted: true }
    )

    ;; Increment global document tracking counter
    (var-set global-document-counter new-document-id)
    (ok new-document-id)
  )
)

;; Enhanced Document Cataloging Alternative
(define-public (submit-research-documentation (heading (string-ascii 80)) (byte-size uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (let
    (
      (assigned-document-id (+ (var-get global-document-counter) u1))
    )
    ;; Multi-layer validation framework
    (asserts! (> (len heading) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len heading) u81) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (> byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (> (len summary) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len summary) u257) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (validate-tag-collection tags) ERR_TITLE_VALIDATION_FAILED)

    ;; Insert document into quantum research vault
    (map-insert quantum-document-registry
      { document-identifier: assigned-document-id }
      {
        document-heading: heading,
        original-contributor: tx-sender,
        content-byte-size: byte-size,
        registration-height: block-height,
        research-summary: summary,
        classification-tags: tags
      }
    )

    ;; Initialize contributor access control
    (map-insert researcher-permissions
      { document-identifier: assigned-document-id, academic-user: tx-sender }
      { access-granted: true }
    )

    ;; Update global document sequence tracker
    (var-set global-document-counter assigned-document-id)
    (ok assigned-document-id)
  )
)

;; Document Metadata Revision Protocol
(define-public (revise-document-attributes (doc-id uint) (updated-heading (string-ascii 80)) (updated-byte-size uint) (updated-summary (string-ascii 256)) (updated-tags (list 8 (string-ascii 40))))
  (let
    (
      (existing-document (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Verify document existence in registry
    (asserts! (document-registered-check doc-id) ERR_DOCUMENT_NOT_FOUND)
    ;; Authenticate original contributor authority
    (asserts! (is-eq (get original-contributor existing-document) tx-sender) ERR_PERMISSION_DENIED)

    ;; Validate revised metadata parameters
    (asserts! (> (len updated-heading) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len updated-heading) u81) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (> updated-byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< updated-byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (> (len updated-summary) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len updated-summary) u257) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (validate-tag-collection updated-tags) ERR_TITLE_VALIDATION_FAILED)

    ;; Execute metadata update while preserving immutable attributes
    (map-set quantum-document-registry
      { document-identifier: doc-id }
      (merge existing-document { 
        document-heading: updated-heading, 
        content-byte-size: updated-byte-size, 
        research-summary: updated-summary, 
        classification-tags: updated-tags 
      })
    )
    (ok true)
  )
)

;; Document Removal Protocol - Permanently deletes from vault
(define-public (remove-document-from-vault (doc-id uint))
  (let
    (
      (target-document (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Confirm document exists in vault
    (asserts! (document-registered-check doc-id) ERR_DOCUMENT_NOT_FOUND)
    ;; Verify contributor has removal authority
    (asserts! (is-eq (get original-contributor target-document) tx-sender) ERR_PERMISSION_DENIED)

    ;; Execute document removal from quantum vault
    (map-delete quantum-document-registry { document-identifier: doc-id })
    (ok true)
  )
)

;; User Interface Generation and Display Functions

;; Creates comprehensive document display interface
(define-public (build-document-presentation (doc-id uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Generate structured display object
    (ok {
      interface-title: "Quantum Research Document Details",
      document-heading: (get document-heading document-record),
      original-contributor: (get original-contributor document-record),
      research-summary: (get research-summary document-record),
      classification-tags: (get classification-tags document-record)
    })
  )
)

;; Generates formatted document view for frontend rendering
(define-public (construct-document-interface (doc-id uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Build complete interface data structure
    (ok {
      heading: (get document-heading document-record),
      contributor: (get original-contributor document-record),
      byte-size: (get content-byte-size document-record),
      summary: (get research-summary document-record),
      tags: (get classification-tags document-record)
    })
  )
)

;; High-Performance Document Retrieval Functions

;; Retrieves essential document information with minimal overhead
(define-public (fetch-document-essentials (doc-id uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Return core document attributes only
    (ok {
      document-heading: (get document-heading document-record),
      original-contributor: (get original-contributor document-record),
      content-byte-size: (get content-byte-size document-record)
    })
  )
)
;; Optimized function returns minimal document data to reduce gas costs

;; Ultra-lightweight document identification retrieval
(define-public (get-document-basics (doc-id uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    ;; Return only critical identification data for maximum performance
    (ok {
      document-heading: (get document-heading document-record),
      original-contributor: (get original-contributor document-record)
    })
  )
)
;; Performance-optimized function provides essential identification only

;; Dedicated research summary extraction function
(define-public (extract-research-summary (doc-id uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-document-registry { document-identifier: doc-id }) ERR_DOCUMENT_NOT_FOUND))
    )
    (ok (get research-summary document-record))
  )
)

;; Document Submission Pre-validation Framework
(define-public (pre-validate-document-submission (heading (string-ascii 80)) (byte-size uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (begin
    ;; Execute comprehensive heading validation
    (asserts! (> (len heading) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len heading) u81) ERR_TITLE_VALIDATION_FAILED)

    ;; Execute byte-size constraint validation
    (asserts! (> byte-size u0) ERR_DOCUMENT_SIZE_INVALID)
    (asserts! (< byte-size u2000000000) ERR_DOCUMENT_SIZE_INVALID)

    ;; Execute research summary validation
    (asserts! (> (len summary) u0) ERR_TITLE_VALIDATION_FAILED)
    (asserts! (< (len summary) u257) ERR_TITLE_VALIDATION_FAILED)

    ;; Execute classification tag validation
    (asserts! (validate-tag-collection tags) ERR_TITLE_VALIDATION_FAILED)

    ;; All validation checks successfully completed
    (ok true)
  )
)

;; Additional utility function for document counter retrieval
(define-public (get-current-document-counter)
  (ok (var-get global-document-counter))
)


