/* ====================================================================
   load_area.p  -  ASCII (.d) load of every table in ONE storage area
   Called by the generated load_<area>.sh:
       _progres -b <connect> -p load_area.p -param "AreaName|area_dir"
   Environment: LOAD_ROOT, TENANTS (ALL | NONE | t1,t2)

   Reads the layout written by dump_area.p:
       $LOAD_ROOT/<area_dir>/shared/<dumpname>.d
       $LOAD_ROOT/<area_dir>/default/<dumpname>.d
       $LOAD_ROOT/<area_dir>/<tenant>/<dumpname>.d
   The schema (.df) and the tenants must already exist in the target
   database.  Must be run as a SUPER-TENANT user.
   Error files written by load_d.p (<dumpname>.e) end up in the working
   directory (LOG_DIR) and are renamed to <dumpname>.<dir>.e
   ==================================================================== */

DEFINE VARIABLE cParm       AS CHARACTER NO-UNDO.
DEFINE VARIABLE cArea       AS CHARACTER NO-UNDO.
DEFINE VARIABLE cAreaDir    AS CHARACTER NO-UNDO.
DEFINE VARIABLE cLdb        AS CHARACTER NO-UNDO.
DEFINE VARIABLE cRoot       AS CHARACTER NO-UNDO.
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
       cRoot       = RIGHT-TRIM(getEnv("LOAD_ROOT", getEnv("DUMP_ROOT", ".")), "/")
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
    MESSAGE "LOADFAILED area" QUOTER(cArea) "not found or contains no tables".
    QUIT.
END.

MESSAGE "Loading area" QUOTER(cArea) "-" cLdb "- tenants:" cDefTenant "," cTenantList.

/* ---- 1. shared (non multi-tenant) tables --------------------------- */
FOR EACH ttTbl WHERE NOT ttTbl.isMT:
    RUN loadTable(ttTbl.tblName, ttTbl.dumpName, cRoot + "/" + cAreaDir + "/shared", TRUE).
END.

/* ---- 2. multi-tenant tables, one pass per tenant ------------------- */
IF CAN-FIND(FIRST ttTbl WHERE ttTbl.isMT) THEN DO:
    cAllTenants = cDefTenant + (IF cTenantList = "" THEN "" ELSE "," + cTenantList).
    DO i = 1 TO NUM-ENTRIES(cAllTenants):
        ASSIGN cTenant    = TRIM(ENTRY(i, cAllTenants))
               cTenantDir = IF i = 1 THEN "default" ELSE cTenant.

        FILE-INFO:FILE-NAME = cRoot + "/" + cAreaDir + "/" + cTenantDir.
        IF FILE-INFO:FULL-PATHNAME = ? THEN DO:
            MESSAGE "SKIPPED tenant" QUOTER(cTenant) "- no dump directory"
                    cRoot + "/" + cAreaDir + "/" + cTenantDir.
            NEXT.
        END.
        IF NOT switchTenant(cTenant) THEN DO:
            MESSAGE "LOADFAILED cannot set effective tenant" QUOTER(cTenant)
                    "(super-tenant login required, tenant must exist)".
            iFail = iFail + 1.
            NEXT.
        END.
        FOR EACH ttTbl WHERE ttTbl.isMT:
            RUN loadTable(ttTbl.tblName, ttTbl.dumpName,
                          cRoot + "/" + cAreaDir + "/" + cTenantDir, FALSE).
        END.
    END.
    switchTenant(cDefTenant).
END.

IF iFail > 0 THEN MESSAGE "LOADFAILED area" QUOTER(cArea) "-" iFail "error(s)," iDone "load(s) ok".
ELSE MESSAGE "LOAD-OK area" QUOTER(cArea) "-" iDone "table load(s)".
QUIT.

/* ------------------------------------------------------------------ */
PROCEDURE loadTable:
    DEFINE INPUT PARAMETER pcTable    AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER pcDumpName AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER pcDir      AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER plRequired AS LOGICAL   NO-UNDO.

    DEFINE VARIABLE cInFile  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cErrFile AS CHARACTER NO-UNDO.

    ASSIGN cInFile  = pcDir + "/" + pcDumpName + ".d"
           cErrFile = pcDumpName + ".e".

    FILE-INFO:FILE-NAME = cInFile.
    IF FILE-INFO:FULL-PATHNAME = ? THEN DO:
        IF plRequired THEN DO:
            MESSAGE "LOADFAILED table" pcTable "- dump file missing:" cInFile.
            iFail = iFail + 1.
        END.
        ELSE MESSAGE "SKIPPED table" pcTable "- no dump file" cInFile.
        RETURN.
    END.

    OS-DELETE VALUE(cErrFile).   /* clear stale error file from a previous table */

    RUN VALUE("prodict/load_d.p") (INPUT pcTable, INPUT cInFile) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "LOADFAILED table" pcTable "<-" cInFile ERROR-STATUS:GET-MESSAGE(1).
        iFail = iFail + 1.
        RETURN.
    END.

    /* load_d.p reports row-level problems in <dumpname>.e */
    FILE-INFO:FILE-NAME = cErrFile.
    IF FILE-INFO:FULL-PATHNAME <> ? AND FILE-INFO:FILE-SIZE > 0 THEN DO:
        MESSAGE "LOADFAILED table" pcTable "<-" cInFile "- see error file" cErrFile.
        OS-COMMAND SILENT VALUE("mv -f " + QUOTER(cErrFile) + " "
                   + QUOTER(pcDumpName + "." + REPLACE(SUBSTRING(pcDir, R-INDEX(pcDir, "/") + 1), " ", "_") + ".e")).
        iFail = iFail + 1.
        RETURN.
    END.

    MESSAGE "LOADED" pcTable "<-" cInFile.
    iDone = iDone + 1.
END PROCEDURE.
