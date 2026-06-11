/**
 * Compatibility Report
 *
 * Generates a diagnostics report of the current Office environment,
 * including version info, supported API sets, feature availability,
 * and actionable warnings. Designed for display in a diagnostics UI.
 */
/** A single API set entry in the report */
export interface ReportApiSet {
    name: string;
    version: string;
    supported: boolean;
}
/** A single feature entry in the report */
export interface ReportFeature {
    name: string;
    available: boolean;
    fallback?: string;
}
/** The complete compatibility report */
export interface CompatibilityReport {
    /** Office environment info */
    office: {
        version: string;
        platform: string;
        host: string;
    };
    /** All probed API sets with support status */
    apiSets: ReportApiSet[];
    /** High-level features with availability and fallback info */
    features: ReportFeature[];
    /** Actionable warnings for the current environment */
    warnings: string[];
}
/**
 * Build a compatibility report for the current Office environment.
 *
 * @returns CompatibilityReport suitable for display in a diagnostics UI
 */
export declare function getCompatibilityReport(): CompatibilityReport;
//# sourceMappingURL=compatibility-report.d.ts.map