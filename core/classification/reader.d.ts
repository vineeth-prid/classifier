/**
 * Classification Reader
 *
 * Reads existing classification data from documents.
 * Handles MIP labels, custom properties, and visible markings.
 */
import type { Label } from "../rules/types";
/** Information about the current classification label on a document */
export interface CurrentLabelInfo {
    /** The label definition object */
    label: Label;
    /** When the label was applied (ISO 8601) */
    setDate: string;
    /** Method used to apply the label */
    method: string;
    /** Unique action ID from the application event */
    actionId: string;
    /** Site/tenant ID */
    siteId: string;
}
/**
 * Read the current classification label from the active document.
 * @param host - The Office host type
 * @returns CurrentLabelInfo if a label is found, null otherwise
 */
export declare function readCurrentLabel(host: Office.HostType): Promise<CurrentLabelInfo | null>;
//# sourceMappingURL=reader.d.ts.map