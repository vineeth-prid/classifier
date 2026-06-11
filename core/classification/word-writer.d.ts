/**
 * Word Writer
 *
 * Handles writing classification labels to Word documents.
 * Writes MIP-compatible custom document properties and
 * inserts visible header/footer markings.
 *
 * Compatibility:
 * - WordApi 1.3+: Full feature support (customProperties, headers, footers)
 * - WordApi 1.1: Falls back to custom XML parts for properties and
 *   body-start insertion for header/footer content.
 */
import type { Label } from "../rules/types";
/** Options for applying a label */
export interface ApplyOptions {
    /** Previous label being replaced (for cleanup) */
    previousLabel?: Label | null;
    /** Optional user justification for downgrade */
    justification?: string;
}
/** Result of applying a label */
export interface ApplyResult {
    success: boolean;
    actionId: string;
    timestamp: string;
    label: Label;
    error?: string;
}
/**
 * Apply a classification label to a Word document.
 * Executes all changes in a single Word.run transaction.
 *
 * Uses feature detection to choose the best available code path:
 * - WordApi 1.3+: custom document properties + section headers/footers
 * - WordApi 1.1: custom XML parts + body-start insertion fallback
 */
export declare function applyLabelToWord(label: Label, options?: ApplyOptions): Promise<ApplyResult>;
//# sourceMappingURL=word-writer.d.ts.map