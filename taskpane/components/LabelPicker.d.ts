/**
 * LabelPicker Component
 *
 * Dropdown/selector for choosing sensitivity labels.
 * Shows loaded labels with color chips and priority info.
 */
import * as React from "react";
import type { Label } from "../../core/rules/types";
interface LabelPickerProps {
    /** Currently selected label ID */
    selectedId: string | undefined;
    /** Called when user selects a different label */
    onChange: (label: Label) => void;
    /** Whether the picker is disabled */
    disabled?: boolean;
}
export declare const LabelPicker: React.FC<LabelPickerProps>;
export {};
//# sourceMappingURL=LabelPicker.d.ts.map