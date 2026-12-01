/* count-records.p
   Counts records in each user table of all connected databases */

   DEFINE VARIABLE iDb      AS INTEGER   NO-UNDO.
   DEFINE VARIABLE cDbName  AS CHARACTER NO-UNDO.
   DEFINE VARIABLE cTable   AS CHARACTER NO-UNDO.
   DEFINE VARIABLE iCount   AS INT64     NO-UNDO.
   DEFINE VARIABLE iTotal   AS INT64     NO-UNDO.
   DEFINE VARIABLE iTables  AS INTEGER   NO-UNDO.
   DEFINE VARIABLE hFileBuf AS HANDLE    NO-UNDO.
   DEFINE VARIABLE hFileQry AS HANDLE    NO-UNDO.
   DEFINE VARIABLE hBuffer  AS HANDLE    NO-UNDO.
   DEFINE VARIABLE hQuery   AS HANDLE    NO-UNDO.

   DEFINE TEMP-TABLE tt-result NO-UNDO
       FIELD r-db    AS CHARACTER FORMAT "x(20)"
       FIELD r-table AS CHARACTER FORMAT "x(40)"
       FIELD r-count AS INT64     FORMAT ">>>,>>>,>>>,>>9"
       INDEX i-main IS PRIMARY r-db r-table.

   DO iDb = 1 TO NUM-DBS:

       cDbName = LDBNAME(iDb).

       CREATE BUFFER hFileBuf FOR TABLE cDbName + "._File".
       CREATE QUERY hFileQry.
       hFileQry:SET-BUFFERS(hFileBuf).
       hFileQry:QUERY-PREPARE(
                "FOR EACH " + cDbName + "._File NO-LOCK " +
                "WHERE " + cDbName + "._File._Tbl-Type = 'T' " +
                "AND NOT " + cDbName + "._File._Hidden").
       hFileQry:QUERY-OPEN().

       REPEAT:
           hFileQry:GET-NEXT().
           IF hFileQry:QUERY-OFF-END THEN LEAVE.

           cTable = hFileBuf:BUFFER-FIELD("_File-Name"):BUFFER-VALUE.

           CREATE BUFFER hBuffer FOR TABLE cDbName + "." + cTable NO-ERROR.
           IF ERROR-STATUS:ERROR OR NOT VALID-HANDLE(hBuffer) THEN NEXT.

           CREATE QUERY hQuery.
           hQuery:SET-BUFFERS(hBuffer).
           hQuery:QUERY-PREPARE("PRESELECT EACH " + cTable + " NO-LOCK").
           hQuery:QUERY-OPEN().
           iCount = hQuery:NUM-RESULTS.
           hQuery:QUERY-CLOSE().
           DELETE OBJECT hQuery.
           DELETE OBJECT hBuffer.

           CREATE tt-result.
           ASSIGN
               tt-result.r-db    = cDbName
               tt-result.r-table = cTable
               tt-result.r-count = iCount.

           iTotal  = iTotal + iCount.
           iTables = iTables + 1.
       END.

       hFileQry:QUERY-CLOSE().
       DELETE OBJECT hFileQry.
       DELETE OBJECT hFileBuf.
   END.

   FOR EACH tt-result:
       DISPLAY 
           tt-result.r-db    LABEL "Database"
           tt-result.r-table LABEL "Table"
           tt-result.r-count LABEL "Records"
       WITH WIDTH 100.
   END.

   DISPLAY 
       iTables LABEL "Tables counted" FORMAT ">>>,>>9"
       iTotal  LABEL "Total records"  FORMAT ">>>,>>>,>>>,>>9"
   WITH SIDE-LABELS.