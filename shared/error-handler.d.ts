/**
 * Error Handler
 *
 * Structured error handling for the OilGas Document Classifier.
 * Provides typed errors with rich context, formatting helpers,
 * console logging, and a remote audit hook (no-op for v1).
 */
import type { OfficeVersionInfo } from "./host-detector";
/**
 * Structured context captured when an Office.js operation fails.
 */
export interface ClassifierErrorContext {
    /** The Office API that was being called when the error occurred */
    apiAttempted: string;
    /** The fallback strategy that was attempted, if any */
    fallbackAttempted: string | null;
    /** Office host and version at time of failure */
    hostContext: OfficeVersionInfo;
    /** Which API requirement sets were available */
    apiSetAvailability: Record<string, boolean>;
    /** The original error thrown by Office.js */
    originalError: unknown;
}
/**
 * Application-specific error with structured diagnostic context.
 * Extends Error so it works with standard try/catch and React ErrorBoundary.
 */
export declare class ClassifierError extends Error {
    /** Structured context about the failure */
    context: ClassifierErrorContext;
    /** HTTP-style error code for categorization */
    code: string;
    /** Timestamp when the error occurred */
    timestamp: string;
    constructor(message: string, context: Omit<ClassifierErrorContext, "hostContext"> & {
        hostContext?: OfficeVersionInfo;
    }, code?: string);
    /**
     * Get a plain-object representation suitable for JSON serialization.
     */
    toJSON(): Record<string, unknown>;
}
/**
 * Format a ClassifierError (or any error) for human-readable display.
 * Returns a multi-line string with the error message and key context fields.
 */
export declare function formatClassifierError(error: unknown): string;
/**
 * Log a ClassifierError to the console with full structured context.
 * Also logs the original error separately for deep inspection.
 */
export declare function logClassifierError(error: unknown): void;
/**
 * Send an error to a remote audit log.
 *
 * v1 on-prem: This is a no-op. Future versions can wire this to a
 * SIEM endpoint, App Insights, or internal audit API.
 *
 * @param error - The error to log remotely
 * @returns Promise that resolves when the remote log is sent (or immediately for no-op)
 */
export declare function sendToRemoteAudit(error: unknown): Promise<void>;
/**
 * Build an apiSetAvailability map from the current Office environment.
 * Probes the API sets most relevant to classification operations.
 */
export declare function buildApiSetAvailability(): Record<string, boolean>;
/**
 * Copy error details to the clipboard in a structured format.
 * Falls back to a plain text representation if the Clipboard API is unavailable.
 */
export declare function copyErrorToClipboard(error: unknown): Promise<boolean>;
//# sourceMappingURL=error-handler.d.ts.map