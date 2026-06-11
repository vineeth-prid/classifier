/**
 * Constants
 *
 * Application-wide constants for the Document Classifier add-in.
 * Includes API set requirements, storage keys, MIP property builders, and default values.
 */
/** Application version — bump on release */
export declare const APP_VERSION = "1.0.0";
/** Application display name */
export declare const APP_NAME = "OilGas Classifier";
export declare const MIN_WORD_API_VERSION = "1.1";
export declare const MIN_POWERPOINT_API_VERSION = "1.1";
export declare const STORAGE_PREFIX = "OILGAS_DOC_CLASSIFIER_";
export declare const AUDIT_LOG_KEY = "OILGAS_DOC_CLASSIFIER_AUDIT_LOG";
export declare const USER_SETTINGS_KEY = "OILGAS_DOC_CLASSIFIER_SETTINGS";
export declare const DEFAULT_LOCALE = "en-US";
export declare const MAX_AUDIT_LOG_ENTRIES = 1000;
/** MIP custom document property prefix */
export declare const MSIP_LABEL_PROPERTY_PREFIX = "MSIP_Label_";
/** Suffix for the "enabled" property (whether the label is active) */
export declare const MSIP_ENABLED_SUFFIX = "_Enabled";
/** Suffix for the "name" property (label display name) */
export declare const MSIP_NAME_SUFFIX = "_Name";
/** Suffix for the "date" property (when the label was applied) */
export declare const MSIP_DATE_SUFFIX = "_Date";
/** Suffix for the "method" property (how the label was applied) */
export declare const MSIP_METHOD_SUFFIX = "_Method";
/** Suffix for the "siteId" property (tenant/org identifier) */
export declare const MSIP_SITEID_SUFFIX = "_SiteId";
/** Suffix for the "actionId" property (unique action identifier) */
export declare const MSIP_ACTIONID_SUFFIX = "_ActionId";
/** Suffix for the "contentBits" property (bitmask of visible markings) */
export declare const MSIP_CONTENTBITS_SUFFIX = "_ContentBits";
/**
 * Build the MSIP "enabled" property key for a given label GUID.
 * @param guid — The label's UUID (with or without braces)
 * @returns Property name like "MSIP_Label_a0000000-0000-4000-a000-000000000001_Enabled"
 */
export declare function buildMsipEnabledKey(guid: string): string;
/**
 * Build the MSIP "name" property key for a given label GUID.
 * @param guid — The label's UUID
 * @returns Property name like "MSIP_Label_..._Name"
 */
export declare function buildMsipNameKey(guid: string): string;
/**
 * Build the MSIP "date" property key for a given label GUID.
 * @param guid — The label's UUID
 * @returns Property name like "MSIP_Label_..._Date"
 */
export declare function buildMsipDateKey(guid: string): string;
/**
 * Build the MSIP "method" property key for a given label GUID.
 * @param guid — The label's UUID
 * @returns Property name like "MSIP_Label_..._Method"
 */
export declare function buildMsipMethodKey(guid: string): string;
/**
 * Build the MSIP "siteId" property key for a given label GUID.
 * @param guid — The label's UUID
 * @returns Property name like "MSIP_Label_..._SiteId"
 */
export declare function buildMsipSiteIdKey(guid: string): string;
/**
 * Build the MSIP "actionId" property key for a given label GUID.
 * @param guid — The label's UUID
 * @returns Property name like "MSIP_Label_..._ActionId"
 */
export declare function buildMsipActionIdKey(guid: string): string;
/**
 * Build the MSIP "contentBits" property key for a given label GUID.
 * @param guid — The label's UUID
 * @returns Property name like "MSIP_Label_..._ContentBits"
 */
export declare function buildMsipContentBitsKey(guid: string): string;
/**
 * Default tenant SiteId GUID for on-prem deployments.
 * In a cloud-connected environment this would come from Azure AD / Entra ID.
 * For on-prem/air-gapped installs we bake in a fixed org-level GUID.
 */
export declare const DEFAULT_SITE_ID = "00000000-0000-0000-0000-000000000001";
//# sourceMappingURL=constants.d.ts.map