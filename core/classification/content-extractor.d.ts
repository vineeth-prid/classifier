/**
 * Content Extractor
 *
 * Extracts document body text for analysis by the rule engine.
 * Handles Word and PowerPoint specific extraction logic.
 * Only executes in the Office host — never in Node.
 */
/** A named section of extracted content */
export interface ContentSection {
    /** Section name (e.g. "Body", "Header", "Slide 1") */
    name: string;
    /** Extracted plain text */
    text: string;
}
/** Document metadata captured during extraction */
export interface DocMetadata {
    /** Host application: "Word" | "PowerPoint" */
    host: string;
    /** Total character count across all sections */
    totalLength: number;
    /** Number of sections extracted */
    sectionCount: number;
    /** Extraction duration in milliseconds */
    extractionTimeMs: number;
}
/** Complete result of content extraction */
export interface ExtractedContent {
    /** Concatenated plain text of all sections */
    plainText: string;
    /** Individual sections with names */
    sections: ContentSection[];
    /** Document metadata */
    metadata: DocMetadata;
}
/**
 * Extract text content from a Word document.
 * Reads body text, headers, and footers separately so existing
 * classification markings can be detected.
 */
export declare function extractFromWord(): Promise<ExtractedContent>;
/**
 * Extract text content from a PowerPoint presentation.
 * Iterates all slides and reads text from each shape's text frame.
 */
export declare function extractFromPowerPoint(): Promise<ExtractedContent>;
/**
 * Dispatch content extraction by host application.
 * @param host - The Office host type from Office.context.host
 * @returns ExtractedContent for the active document
 * @throws Error if host is not Word or PowerPoint
 */
export declare function extractFromHost(host: Office.HostType): Promise<ExtractedContent>;
//# sourceMappingURL=content-extractor.d.ts.map