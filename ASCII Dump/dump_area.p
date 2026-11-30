/* ====================================================================
   dump_area.p  -  ASCII (.d) dump of every table in ONE storage area
   Called by the generated dump_<area>.sh:
       _progres -b <connect> -p dump_area.p -param "AreaName|area_dir"
   Environment: DUMP_ROOT, TENANTS (ALL | NONE | t1,t2), CODEPAGE

   Output layout:
       $DUMP_ROOT/<area_dir>/shared/<dumpname>.d      non-multi-tenant tables
       $DUMP_ROOT/<area_dir>/default/<dumpname>.d     multi-tenant, default tenant
       $DUMP_ROOT/<area_dir>/<tenant>/<dumpname>.d    multi-tenant, per tenant
   Must be run as a SUPER-TENANT user.
   ==================================================================== */

DEFINE VARIABLE cParm       AS CHARACTER NO-UNDO.
DEFINE VARIABLE cArea       AS CHARACTER NO-UNDO.
DEFINE VARIABLE cAreaDir    AS CHARACTER NO-UNDO.
DEFINE VARIABLE cLdb        AS CHARACTER NO-UNDO.
DEFINE VARIABLE cRoot       AS CHARACTER NO-UNDO.
DEFINE VARIABLE cCodepage   AS CHARACTER NO-UNDO.
DEFINE VARIABLE cTenantSpec AS CHARACTER NO-UNDO.
DEFINE VARIABLE cTenantList AS CHARACTER NO-UNDO.
DEFINE VARIABLE cDefTenant  AS CHARACTER NO-UNDO.
DEFINE VARIABLE cAllTenants AS CHARACTER NO-UNDO.
DEFINE VARIABLE cTenant     AS CHARACTER NO-UNDO.
DEFINE VARIABLE cTenantDir  AS CHARACTER NO-UNDO.
DEFINE VARIABLE iFail       AS INTEGER   NO-UNDO.
DEFINE VARIABLE iDone       AS INTEGER   NO-UNDO.
DEFINE VARIABLE i           AS INTEGER   NO-UNDO.

DEFINE TEMP-TABLE ttTbl NO-UNDO
    FIELD tblName  AS CHARACTER
    FIELD dumpName AS CHARACTER
    FIELD isMT     AS LOGICAL
    INDEX ixName IS PRIMARY tblName.

FUNCTION getEnv RETURNS CHARACTER (INPUT pcName AS CHARACTER, INPUT pcDefault AS CHARACTER):
    DEFINE VARIABLE c AS CHARACTER NO-UNDO.
    c = OS-GETENV(pcName).
    IF c = ? OR c = "" THEN RETURN pcDefault.
    RETURN c.
END FUNCTION.

FUNCTION switchTenant RETURNS LOGICAL (INPUT pcName AS CHARACTER):
    DEFINE VARIABLE lRet AS LOGICAL NO-UNDO.
    lRet = SET-EFFECTIVE-TENANT(pcName, cLdb) NO-ERROR.
    IF ERROR-STATUS:ERROR OR lRet <> TRUE THEN RETURN FALSE.
    RETURN TRUE.
END FUNCTION.

/* ---- parameters ---------------------------------------------------- */
ASSIGN cParm       = SESSION:PARAMETER
       cArea       = ENTRY(1, cParm, "|")
       cAreaDir    = IF NUM-ENTRIES(cParm, "|") > 1 THEN ENTRY(2, cParm, "|")
                     ELSE LC(REPLACE(cArea, " ", "_"))
       cLdb        = LDBNAME(1)
       cRoot       = RIGHT-TRIM(getEnv("DUMP_ROOT", "."), "/")
       cCodepage   = getEnv("CODEPAGE", "")
       cTenantSpec = getEnv("TENANTS", "ALL").

CREATE ALIAS DICTDB FOR DATABASE VALUE(cLdb).

cDefTenant = GET-EFFECTIVE-TENANT-NAME(cLdb) NO-ERROR.
IF ERROR-STATUS:ERROR OR cDefTenant = ? THEN cDefTenant = "Default".

/* ---- tenants to process -------------------------------------------- */
IF cTenantSpec = "ALL" THEN DO:
    FOR EACH _Tenant NO-LOCK WHERE _Tenant._Tenantid > 0 BY _Tenant._Tenantid:
        cTenantList = cTenantList + (IF cTenantList = "" THEN "" ELSE ",")
                    + TRIM(_Tenant._Tenant-Name).
    END.
END.
ELSE IF cTenantSpec = "NONE" THEN cTenantList = "".
ELSE cTenantList = cTenantSpec.

/* ---- tables of this area ------------------------------------------- */
FOR EACH _Area NO-LOCK WHERE _Area._Area-name = cArea:
    FOR EACH _StorageObject NO-LOCK
        WHERE _StorageObject._Area-number = _Area._Area-number
          AND _StorageObject._Object-type = 1
          AND _StorageObject._Partitionid = 0,
        FIRST _File NO-LOCK
        WHERE _File._File-number = _StorageObject._Object-number
          AND NOT _File._Hidden
          AND _File._Tbl-type = "T":
        CREATE ttTbl.
        ASSIGN ttTbl.tblName  = _File._File-name
               ttTbl.dumpName = _File._Dump-name
               ttTbl.isMT     = _File._File-attributes[1].
    END.
END.

IF NOT CAN-FIND(FIRST ttTbl) THEN DO:
    MESSAGE "DUMPFAILED area" QUOTER(cArea) "not found or contains no tables".
    QUIT.
END.

MESSAGE "Dumping area" QUOTER(cArea) "-" cLdb "- tenants:" cDefTenant "," cTenantList.

/* ---- 1. shared (non multi-tenant) tables --------------------------- */
FOR EACH ttTbl WHERE NOT ttTbl.isMT:
    RUN dumpTable(ttTbl.tblName, ttTbl.dumpName, cRoot + "/" + cAreaDir + "/shared").
END.

/* ---- 2. multi-tenant tables, one pass per tenant ------------------- */
IF CAN-FIND(FIRST ttTbl WHERE ttTbl.isMT) THEN DO:
    cAllTenants = cDefTenant + (IF cTenantList = "" THEN "" ELSE "," + cTenantList).
    DO i = 1 TO NUM-ENTRIES(cAllTenants):
        ASSIGN cTenant    = TRIM(ENTRY(i, cAllTenants))
               cTenantDir = IF i = 1 THEN "default" ELSE cTenant.
        IF NOT switchTenant(cTenant) THEN DO:
            MESSAGE "DUMPFAILED cannot set effective tenant" QUOTER(cTenant)
                    "(super-tenant login required, tenant must exist)".
            iFail = iFail + 1.
            NEXT.
        END.
        FOR EACH ttTbl WHERE ttTbl.isMT:
            RUN dumpTable(ttTbl.tblName, ttTbl.dumpName,
                          cRoot + "/" + cAreaDir + "/" + cTenantDir).
        END.
    END.
    /* back to the default tenant */
    switchTenant(cDefTenant).
END.

IF iFail > 0 THEN MESSAGE "DUMPFAILED area" QUOTER(cArea) "-" iFail "error(s)," iDone "dump(s) ok".
ELSE MESSAGE "DUMP-OK area" QUOTER(cArea) "-" iDone "table dump(s)".
QUIT.

/* ------------------------------------------------------------------ */
PROCEDURE dumpTable:
    DEFINE INPUT PARAMETER pcTable    AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER pcDumpName AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER pcDir      AS CHARACTER NO-UNDO.

    DEFINE VARIABLE cOutFile AS CHARACTER NO-UNDO.

    OS-COMMAND SILENT VALUE("mkdir -p " + QUOTER(pcDir)).
    cOutFile = pcDir + "/" + pcDumpName + ".d".

    RUN VALUE("prodict/dump_d.p") (INPUT pcTable, INPUT pcDir, INPUT cCodepage) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "DUMPFAILED table" pcTable "->" cOutFile ERROR-STATUS:GET-MESSAGE(1).
        iFail = iFail + 1.
        RETURN.
    END.

    FILE-INFO:FILE-NAME = cOutFile.
    IF FILE-INFO:FULL-PATHNAME = ? THEN DO:
        MESSAGE "DUMPFAILED table" pcTable "- output file not created:" cOutFile.
        iFail = iFail + 1.
    END.
    ELSE DO:
        MESSAGE "DUMPED" pcTable "->" cOutFile "(" FILE-INFO:FILE-SIZE "bytes )".
        iDone = iDone + 1.
    END.
END PROCEDURE.
