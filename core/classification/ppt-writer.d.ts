/**
 * PowerPoint Writer
 *
 * Handles writing classification labels to PowerPoint presentations.
 * Writes MIP-compatible custom document properties and
 * inserts visible markings (footer text boxes, watermark text boxes) on slides.
 *
 * Compatibility:
 * - PowerPointApi 1.4+: Full feature support (shapes.addTextBox)
 * - PowerPointApi 1.1-1.3: Falls back to slide master footer or title text injection
 *   since shape addition APIs are not available.
 */
import type { Label } from "../rules/types";
import type { ApplyOptions, ApplyResult } from "./word-writer";
export type { ApplyOptions, ApplyResult };
/**
 * Apply a classification label to a PowerPoint presentation.
 * Removes previous classifier shapes, sets MSIP custom properties,
 * and inserts footer/watermark text boxes on every slide.
 *
 * Uses feature detection to choose the best available code path:
 * - PowerPointApi 1.4+: shape.addTextBox for footer/watermark
 * - PowerPointApi 1.1-1.3: slide master footer or title text injection
 */
export declare function applyLabelToPowerPoint(label: Label, options?: ApplyOptions): Promise<ApplyResult>;
//# sourceMappingURL=ppt-writer.d.ts.map