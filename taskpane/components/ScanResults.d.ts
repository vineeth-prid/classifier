/**
 * ScanResults Component
 *
 * Displays the results of the document scan.
 * Shows matched rules, confidence scores, and suggested labels.
 */
import * as React from "react";
import type { ClassificationResult, Label } from "../../core/rules/types";
interface ScanResultsProps {
    /** Classification result from the engine */
    result: ClassificationResult | null;
    /** Currently selected label (may differ from suggestion) */
    selectedLabel: Label | undefined;
    /** Callback to apply the suggested label */
    onApplySuggested: () => void;
    /** Whether apply is in progress */
    isApplying: boolean;
}
export declare const ScanResults: React.FC<ScanResultsProps>;
export {};
//# sourceMappingURL=ScanResults.d.ts.map