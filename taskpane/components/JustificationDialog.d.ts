/**
 * JustificationDialog Component
 *
 * Modal dialog for entering justification when downgrading a label.
 * Required for Restricted → Confidential/Internal/Public moves.
 */
import * as React from "react";
interface JustificationDialogProps {
    /** Whether the dialog is open */
    open: boolean;
    /** Name of the label being downgraded from */
    fromLabel: string;
    /** Name of the label being downgraded to */
    toLabel: string;
    /** Called when user confirms with justification text */
    onConfirm: (justification: string) => void;
    /** Called when user cancels */
    onCancel: () => void;
}
export declare const JustificationDialog: React.FC<JustificationDialogProps>;
export {};
//# sourceMappingURL=JustificationDialog.d.ts.map