/**
 * Host Detector
 *
 * Utilities for detecting whether the add-in is running in
 * Word or PowerPoint, and adapting behavior accordingly.
 * Also provides comprehensive feature detection for Office.js API sets.
 */
/** Supported host names */
export type SupportedHost = "Word" | "PowerPoint" | "Unsupported";
/** Office version info from diagnostics */
export interface OfficeVersionInfo {
    /** Host application name */
    host: string;
    /** Platform (PC, Mac, OfficeOnline, iOS, Android, Universal) */
    platform: string;
    /** Office version string (e.g. "16.0.15601.20148") */
    version: string;
    /** Build number */
    build: string;
}
/** An API set probe result */
export interface ApiSetInfo {
    name: string;
    version: string;
    supported: boolean;
}
/** Feature check result */
export interface FeatureCheck {
    name: string;
    available: boolean;
    /** Name of the fallback strategy, if any */
    fallback?: string;
}
/** Known feature names for hasFeature() */
export type FeatureName = "canInsertWatermark" | "canReadHeader" | "canWriteHeader" | "canWriteCustomProperty" | "canReadCustomProperty" | "canAddSlideShape" | "canUseDialogApi" | "canUseIdentityApi" | "canOpenBrowserWindow";
/**
 * Check whether the add-in is running inside an Office host (Word/PowerPoint).
 * Returns false when opened in a standalone browser.
 */
export declare function isOfficeAvailable(): boolean;
/**
 * Get the current Office host application.
 * @returns 'Word', 'PowerPoint', or 'Unsupported'
 */
export declare function getHost(): SupportedHost;
/**
 * Check if the current host is Word.
 */
export declare function isWord(): boolean;
/**
 * Check if the current host is PowerPoint.
 */
export declare function isPowerPoint(): boolean;
/**
 * Check if a specific Office requirement set is supported.
 * @param set - Requirement set name (e.g. "WordApi", "PowerPointApi")
 * @param version - Minimum version string (e.g. "1.3")
 * @returns true if the requirement set is supported at the given version
 */
export declare function isFeatureSupported(set: string, version: string): boolean;
/**
 * Get Office version and platform diagnostics.
 * @returns OfficeVersionInfo from Office.context.diagnostics
 */
export declare function getOfficeVersion(): OfficeVersionInfo;
/**
 * Probe common API sets and return their support status.
 * Probes WordApi, PowerPointApi, CustomXmlParts, IdentityAPI,
 * OpenBrowserWindowApi, and DialogApi at standard versions.
 *
 * @returns Array of {name, version, supported} for each probed set
 */
export declare function getSupportedApiSets(): ApiSetInfo[];
/**
 * Check whether a high-level feature is available.
 * Maps semantic feature names to specific API set checks internally.
 *
 * @param feature - Semantic feature name (e.g. "canInsertWatermark")
 * @returns true if the feature is available without fallbacks
 */
export declare function hasFeature(feature: FeatureName): boolean;
/**
 * Get a human-readable description of the fallback strategy for a feature.
 *
 * @param feature - Semantic feature name
 * @returns Description string, or null if no fallback exists
 */
export declare function getFeatureFallback(feature: FeatureName): string | null;
//# sourceMappingURL=host-detector.d.ts.map