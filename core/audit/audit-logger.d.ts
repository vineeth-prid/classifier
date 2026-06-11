/**
 * Audit Logger
 *
 * Local audit logging for classification actions.
 * Stores a ring buffer of the last 100 events inside the document
 * via Office.context.document.settings (air-gap compatible, no server).
 */
/** Types of auditable actions */
export type AuditAction = "apply" | "override" | "scan" | "read";
/** A single audit event */
export interface AuditEvent {
    /** ISO 8601 timestamp */
    timestamp: string;
    /** User identity (display name or 'unknown') */
    userIdentity: string;
    /** Action performed */
    action: AuditAction;
    /** Label name before the action (null if none) */
    labelBefore: string | null;
    /** Label name after the action */
    labelAfter: string;
    /** Unique action ID from the label application */
    actionId: string;
    /** Optional justification text for downgrade/override */
    justification?: string;
    /** IDs of rules that matched during a scan */
    matchedRuleIds: string[];
}
/**
 * Append an audit event to the document's local ring buffer.
 * Automatically trims to the last MAX_AUDIT_LOG_ENTRIES entries.
 *
 * @param event - The audit event to log
 * @throws If the document settings cannot be persisted
 */
export declare function logEvent(event: AuditEvent): Promise<void>;
/**
 * Read all audit events from the document.
 * @returns Array of audit events (oldest first)
 */
export declare function readAuditLog(): AuditEvent[];
/**
 * Clear the audit log from the document.
 */
export declare function clearAuditLog(): Promise<void>;
//# sourceMappingURL=audit-logger.d.ts.map