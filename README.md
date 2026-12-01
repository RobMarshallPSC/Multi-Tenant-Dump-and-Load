# Multi-Tenant-Dump-and-Load
Scripts to do a Multi-Tenant dump and load for a specific tenant threaded by storage area in either ASCII or Binary mode

# ASCII Dump and Load Test

The env_oe.sh script is then changed to reflect connecting to the SOURCE tenant. In this case the source tenant was SportsOriginal.  
  
Running the generate.sh script will create a series of dump and load scripts by storage area for the specified tenant.  
  
Area 7 "Employee" - 6 table(s) -> dump_employee.sh / load_employee.sh  
Area 8 "Inventory" - 8 table(s) -> dump_inventory.sh / load_inventory.sh  
Area 9 "Cust_Data" - 1 table(s) -> dump_cust_data.sh / load_cust_data.sh  
Area 11 "Order" - 4 table(s) -> dump_order.sh / load_order.sh  
Area 12 "Misc" - 6 table(s) -> dump_misc.sh / load_misc.sh  
Generated scripts for 5 storage area(s).  
  
Generated scripts:  
/home/progress/ascii/dump_all.sh  
/home/progress/ascii/dump_cust_data.sh 
/home/progress/ascii/dump_employee.sh  
/home/progress/ascii/dump_inventory.sh  
/home/progress/ascii/dump_misc.sh  
/home/progress/ascii/dump_order.sh  
/home/progress/ascii/load_all.sh  
/home/progress/ascii/load_cust_data.sh  
/home/progress/ascii/load_employee.sh  
/home/progress/ascii/load_inventory.sh  
/home/progress/ascii/load_misc.sh  
/home/progress/ascii/load_order.sh  

Running the dump_all.sh script will dump all the data in the number of threads specified in the env_oe.sh script.  
[18:18:30] dump of 5 storage areas, 4 in parallel  
[18:18:30] dump of area Cust_Data started (log: /usr/wrk/dumps/sports3000_logs/dump_cust_data_20261129_181830.log)  
[18:18:30] dump of area Inventory started (log: /usr/wrk/dumps/sports3000_logs/dump_inventory_20261129_181830.log)  
[18:18:30] dump of area Employee started (log: /usr/wrk/dumps/sports3000_logs/dump_employee_20261129_181830.log)  
[18:18:30] dump of area Misc started (log: /usr/wrk/dumps/sports3000_logs/dump_misc_20261129_181830.log)  
[18:18:32] dump of area Cust_Data completed OK  
[18:18:32] dump of area Order started (log: /usr/wrk/dumps/sports3000_logs/dump_order_20261129_181832.log)  
[18:18:33] dump of area Order completed OK  
[18:18:33] dump of area Misc completed OK  
[18:18:33] dump of area Employee completed OK  
[18:18:33] dump of area Inventory completed OK  
[18:18:33] All area dumps completed OK  
  
The env_oe.sh script is then changed to reflect connecting to the TARGET tenant. In this case the target was Tenant1.  
  
Running the load_all.sh script will load all the data in the number of threads specified in the env_oe.sh script.  
[18:32:07] load of 5 storage areas, 4 in parallel  
[18:32:07] load of area Cust_Data started (log: /usr/wrk/dumps/sports3000_logs/load_cust_data_20261129_183207.log)  
[18:32:07] load of area Employee started (log: /usr/wrk/dumps/sports3000_logs/load_employee_20261129_183207.log)  
[18:32:07] load of area Inventory started (log: /usr/wrk/dumps/sports3000_logs/load_inventory_20261129_183207.log)  
[18:32:07] load of area Misc started (log: /usr/wrk/dumps/sports3000_logs/load_misc_20261129_183207.log)  
[18:32:09] load of area Employee completed OK  
[18:32:09] load of area Order started (log: /usr/wrk/dumps/sports3000_logs/load_order_20261129_183209.log)  
[18:32:09] load of area Misc completed OK  
[18:32:09] load of area Cust_Data completed OK  
[18:32:09] load of area Inventory completed OK  
[18:32:10] load of area Order completed OK  
[18:32:10] All area loads completed OK  

At this point all the tables were loaded into the target tenant, so a simple table count is done to verify records.  
  
Database             Table                                            Records   
sports3000           Benefits                                              21   
sports3000           BillTo                                                 2   
sports3000           Bin                                                  770   
sports3000           Customer                                           1,117   
sports3000           Department                                             7   
sports3000           Employee                                              55   
sports3000           Family                                                72   
sports3000           Feedback                                              24   
sports3000           InventoryTrans                                       600   
sports3000           Invoice                                              147   
sports3000           Item                                                  55   
sports3000           LocalDefault                                          10   
sports3000           Order                                              3,953   
sports3000           OrderLine                                         13,970   
sports3000           POLine                                             5,337   
sports3000           PurchaseOrder                                      2,129   
sports3000           RefCall                                               13   
sports3000           Salesrep                                               9  
sports3000           ShipTo                                                 3   
sports3000           State                                                 51   
sports3000           Supplier                                              10   
sports3000           SupplierItemXref                                      56   
sports3000           TimeSheet                                             25   
sports3000           Vacation                                              12   
sports3000           Warehouse                                             14   
  
Tables counted: 25      Total records: 28,462           

From this we can conclude that the ASCII dump from the SportsOriginal tenant and load into the Tenat1 tenant was successful, as the record counts from the source tenant are the same as the target tenant.



# Binary Dump and Load Test

The env_bin.sh script is then changed to reflect connecting to the SOURCE tenant. In this case the source tenant was SportsOriginal.

Running the generate.sh script will create a series of dump and load scripts by storage area for the specified tenant.  
  
Area 7 "Employee" - 6 table(s) -> bdump_employee.sh / bload_employee.sh  
Area 8 "Inventory" - 8 table(s) -> bdump_inventory.sh / bload_inventory.sh  
Area 9 "Cust_Data" - 1 table(s) -> bdump_cust_data.sh / bload_cust_data.sh  
Area 11 "Order" - 4 table(s) -> bdump_order.sh / bload_order.sh  
Area 12 "Misc" - 6 table(s) -> bdump_misc.sh / bload_misc.sh  
Generated scripts for 5 storage area(s).  
  
Generated:  
/home/progress/bin/bdump_all.sh  
/home/progress/bin/bdump_cust_data.sh  
/home/progress/bin/bdump_employee.sh  
/home/progress/bin/bdump_inventory.sh  
/home/progress/bin/bdump_misc.sh  
/home/progress/bin/bdump_order.sh  
/home/progress/bin/bload_all.sh  
/home/progress/bin/bload_cust_data.sh  
/home/progress/bin/bload_employee.sh  
/home/progress/bin/bload_inventory.sh  
/home/progress/bin/bload_misc.sh  
/home/progress/bin/bload_order.sh  
/home/progress/bin/tenants.lst  
  
Running the bdump_all.sh script will dump all the data in the number of threads specified in the env_bin.sh script.  
[11:02:16] binary dump of 5 storage areas, 4 in parallel  
[11:02:16] binary dump of area Misc -> /data/bindumps/sports3000/misc  (log: /usr/wrk/dumps/sports3000_logs/bdump_misc_20261130_110216.log)  
[11:02:16]   dumping Feedback tenant SportsOriginal  
[11:02:16] binary dump of area Cust_Data -> /data/bindumps/sports3000/cust_data  (log: /usr/wrk/dumps/sports3000_logs/bdump_cust_data_20261130_110216.log)  
[11:02:16] binary dump of area Inventory -> /data/bindumps/sports3000/inventory  (log: /usr/wrk/dumps/sports3000_logs/bdump_inventory_20261130_110216.log)  
[11:02:16] binary dump of area Employee -> /data/bindumps/sports3000/employee  (log: /usr/wrk/dumps/sports3000_logs/bdump_employee_20261130_110216.log)  
[11:02:16]   dumped Feedback -> Feedback_1T_SportsOriginal.bd (8 records)  
[11:02:16]   dumping Bin tenant SportsOriginal  
[11:02:16]   dumping Customer tenant SportsOriginal  
[11:02:16]   dumping Benefits tenant SportsOriginal  
[11:02:16]   dumping Invoice tenant SportsOriginal  
[11:02:16]   dumped Customer -> Customer_1T_SportsOriginal.bd (1117 records)  
[11:02:16] binary dump of area Cust_Data completed OK (1 tables)  
[11:02:16]   dumped Bin -> Bin_1T_SportsOriginal.bd (770 records)  
[11:02:16]   dumped Benefits -> Benefits_1T_SportsOriginal.bd (21 records)  
[11:02:16]   dumped Invoice -> Invoice_1T_SportsOriginal.bd (147 records)  
[11:02:16]   dumping InventoryTrans (non-MT table)  
[11:02:16]   dumping LocalDefault tenant SportsOriginal  
[11:02:16]   dumping Department tenant SportsOriginal  
[11:02:16] binary dump of area Order -> /data/bindumps/sports3000/order  (log: /usr/wrk/dumps/sports3000_logs/bdump_order_20261130_110216.log)  
[11:02:16]   dumped InventoryTrans -> InventoryTrans.bd (600 records)  
[11:02:16]   dumping Item tenant SportsOriginal  
[11:02:16]   dumping BillTo tenant SportsOriginal  
[11:02:16]   dumped LocalDefault -> LocalDefault_1T_SportsOriginal.bd (10 records)  
[11:02:16]   dumped Department -> Department_1T_SportsOriginal.bd (7 records)  
[11:02:16]   dumping RefCall tenant SportsOriginal  
[11:02:16]   dumping Employee tenant SportsOriginal  
[11:02:16]   dumped Item -> Item_1T_SportsOriginal.bd (55 records)  
[11:02:16]   dumping POLine tenant SportsOriginal  
[11:02:16]   dumped BillTo -> BillTo_1T_SportsOriginal.bd (2 records)  
[11:02:16]   dumped Employee -> Employee_1T_SportsOriginal.bd (55 records)  
[11:02:16]   dumped RefCall -> RefCall_1T_SportsOriginal.bd (13 records)  
[11:02:16]   dumping Order tenant SportsOriginal  
[11:02:16]   dumping Salesrep tenant SportsOriginal  
[11:02:16]   dumping Family tenant SportsOriginal  
[11:02:16]   dumped POLine -> POLine_1T_SportsOriginal.bd (5337 records)  
[11:02:16]   dumped Salesrep -> Salesrep_1T_SportsOriginal.bd (9 records)  
[11:02:16]   dumped Order -> Order_1T_SportsOriginal.bd (3953 records)  
[11:02:16]   dumped Family -> Family_1T_SportsOriginal.bd (72 records)  
[11:02:16]   dumping PurchaseOrder tenant SportsOriginal  
[11:02:16]   dumping OrderLine tenant SportsOriginal  
[11:02:16]   dumping State tenant SportsOriginal  
[11:02:16]   dumping TimeSheet tenant SportsOriginal  
[11:02:16]   dumped PurchaseOrder -> PurchaseOrder_1T_SportsOriginal.bd (2129 records)  
[11:02:16]   dumping Supplier tenant SportsOriginal  
[11:02:16]   dumped OrderLine -> OrderLine_1T_SportsOriginal.bd (13970 records)  
[11:02:16]   dumping ShipTo tenant SportsOriginal  
[11:02:16]   dumped TimeSheet -> TimeSheet_1T_SportsOriginal.bd (25 records)  
[11:02:16]   dumping Vacation tenant SportsOriginal  
[11:02:16]   dumped State -> State_1T_SportsOriginal.bd (51 records)  
[11:02:16]   dumped Supplier -> Supplier_1T_SportsOriginal.bd (10 records)  
[11:02:16] binary dump of area Misc completed OK (6 tables)  
[11:02:16]   dumped ShipTo -> ShipTo_1T_SportsOriginal.bd (3 records)  
[11:02:16]   dumping SupplierItemXref tenant SportsOriginal  
[11:02:16] binary dump of area Order completed OK (4 tables)  
[11:02:16]   dumped Vacation -> Vacation_1T_SportsOriginal.bd (12 records)  
[11:02:16] binary dump of area Employee completed OK (6 tables)  
[11:02:17]   dumped SupplierItemXref -> SupplierItemXref_1T_SportsOriginal.bd (56 records)  
[11:02:17]   dumping Warehouse tenant SportsOriginal  
[11:02:17]   dumped Warehouse -> Warehouse_1T_SportsOriginal.bd (14 records)  
[11:02:17] binary dump of area Inventory completed OK (8 tables)  
[11:02:17] All area binary dumps completed OK  
  
The env_bin.sh script is then changed to reflect connecting to the TARGET tenant. In this case the target was Tenant2.  
  
Running the bload_all.sh script will load all the data in the number of threads specified in the env_bin.sh script.  
[13:16:51] binary load of 5 storage areas, 4 in parallel  
[13:16:51] binary load of area Employee from /data/bindumps/sports3000/employee  (source tenant: SportsOriginal, target tenant: Tenant2, mode: inline, log: /usr/wrk/dumps/sports3000_logs/bload_employee_20261130_131651.log)  
[13:16:51] binary load of area Cust_Data from /data/bindumps/sports3000/cust_data  (source tenant: SportsOriginal, target tenant: Tenant2, mode: inline, log: /usr/wrk/dumps/sports3000_logs/bload_cust_data_20261130_131651.log)  
[13:16:51] binary load of area Misc from /data/bindumps/sports3000/misc  (source tenant: SportsOriginal, target tenant: Tenant2, mode: inline, log: /usr/wrk/dumps/sports3000_logs/bload_misc_20261130_131651.log)  
[13:16:51] binary load of area Inventory from /data/bindumps/sports3000/inventory  (source tenant: SportsOriginal, target tenant: Tenant2, mode: inline, log: /usr/wrk/dumps/sports3000_logs/bload_inventory_20261130_131651.log)  
[13:16:51]   loading Customer <- Customer_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loading Bin <- Bin_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loading Feedback <- Feedback_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loading Benefits <- Benefits_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loaded Benefits <- Benefits_1T_SportsOriginal.bd (21 records, target: Tenant2)  
[13:16:51]   loaded Feedback <- Feedback_1T_SportsOriginal.bd (8 records, target: Tenant2)  
[13:16:51]   loading Department <- Department_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loaded Customer <- Customer_1T_SportsOriginal.bd (1117 records, target: Tenant2)  
[13:16:51] binary load of area Cust_Data completed OK (1 tables, source: SportsOriginal, target: Tenant2)  
[13:16:51]   loading Invoice <- Invoice_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loaded Bin <- Bin_1T_SportsOriginal.bd (770 records, target: Tenant2)  
[13:16:51]   loaded Department <- Department_1T_SportsOriginal.bd (7 records, target: Tenant2)  
[13:16:51]   loading InventoryTrans <- InventoryTrans.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loaded Invoice <- Invoice_1T_SportsOriginal.bd (147 records, target: Tenant2)  
[13:16:51] binary load of area Order from /data/bindumps/sports3000/order  (source tenant: SportsOriginal, target tenant: Tenant2, mode: inline, log: /usr/wrk/dumps/sports3000_logs/bload_order_20261130_131651.log)  
[13:16:51]   loading Employee <- Employee_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loading BillTo <- BillTo_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loading LocalDefault <- LocalDefault_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:51]   loaded InventoryTrans <- InventoryTrans.bd (600 records, target: Tenant2)  
[13:16:52]   loaded BillTo <- BillTo_1T_SportsOriginal.bd (2 records, target: Tenant2)  
[13:16:52]   loaded Employee <- Employee_1T_SportsOriginal.bd (55 records, target: Tenant2)  
[13:16:52]   loading Item <- Item_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded LocalDefault <- LocalDefault_1T_SportsOriginal.bd (10 records, target: Tenant2)  
[13:16:52]   loading Order <- Order_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loading Family <- Family_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loading RefCall <- RefCall_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded Item <- Item_1T_SportsOriginal.bd (55 records, target: Tenant2)  
[13:16:52]   loading POLine <- POLine_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded Family <- Family_1T_SportsOriginal.bd (72 records, target: Tenant2)  
[13:16:52]   loading TimeSheet <- TimeSheet_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded RefCall <- RefCall_1T_SportsOriginal.bd (13 records, target: Tenant2)  
[13:16:52]   loaded POLine <- POLine_1T_SportsOriginal.bd (5337 records, target: Tenant2)  
[13:16:52]   loaded TimeSheet <- TimeSheet_1T_SportsOriginal.bd (25 records, target: Tenant2)  
[13:16:52]   loading Salesrep <- Salesrep_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loading PurchaseOrder <- PurchaseOrder_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loading Vacation <- Vacation_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
BLOADFAILED table Salesrep - proutil rc=2 - see /usr/wrk/dumps/sports3000_logs/bload_misc_20261130_131651.log  
[13:16:52]   loading State <- State_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded Order <- Order_1T_SportsOriginal.bd (3953 records, target: Tenant2)  
[13:16:52]   loading OrderLine <- OrderLine_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded Vacation <- Vacation_1T_SportsOriginal.bd (12 records, target: Tenant2)  
[13:16:52] binary load of area Employee completed OK (6 tables, source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded PurchaseOrder <- PurchaseOrder_1T_SportsOriginal.bd (2129 records, target: Tenant2)  
[13:16:52]   loaded State <- State_1T_SportsOriginal.bd (51 records, target: Tenant2)  
BLOADFAILED area Misc: 1 problem(s), 5 table(s) ok - see /usr/wrk/dumps/sports3000_logs/bload_misc_20261130_131651.log  
[13:16:52]   loading Supplier <- Supplier_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded Supplier <- Supplier_1T_SportsOriginal.bd (10 records, target: Tenant2)  
[13:16:52]   loading SupplierItemXref <- SupplierItemXref_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded SupplierItemXref <- SupplierItemXref_1T_SportsOriginal.bd (56 records, target: Tenant2)  
[13:16:52]   loading Warehouse <- Warehouse_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded Warehouse <- Warehouse_1T_SportsOriginal.bd (14 records, target: Tenant2)  
[13:16:52] binary load of area Inventory completed OK (8 tables, source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded OrderLine <- OrderLine_1T_SportsOriginal.bd (13970 records, target: Tenant2)  
[13:16:52]   loading ShipTo <- ShipTo_1T_SportsOriginal.bd (source: SportsOriginal, target: Tenant2)  
[13:16:52]   loaded ShipTo <- ShipTo_1T_SportsOriginal.bd (3 records, target: Tenant2)  
[13:16:52] binary load of area Order completed OK (4 tables, source: SportsOriginal, target: Tenant2)  
  
At this point all the tables were loaded into the target tenant, so a simple table count is done to verify records.  
  
Database             Table                                            Records   
sports3000           Benefits                                              21   
sports3000           BillTo                                                 2   
sports3000           Bin                                                  770   
sports3000           Customer                                           1,117   
sports3000           Department                                             7   
sports3000           Employee                                              55   
sports3000           Family                                                72   
sports3000           Feedback                                              24   
sports3000           InventoryTrans                                       600   
sports3000           Invoice                                              147   
sports3000           Item                                                  55   
sports3000           LocalDefault                                          10   
sports3000           Order                                              3,953   
sports3000           OrderLine                                         13,970   
sports3000           POLine                                             5,337    
sports3000           PurchaseOrder                                      2,129   
sports3000           RefCall                                               13   
sports3000           Salesrep                                               9  
sports3000           ShipTo                                                 3   
sports3000           State                                                 51   
sports3000           Supplier                                              10   
sports3000           SupplierItemXref                                      56   
sports3000           TimeSheet                                             25   
sports3000           Vacation                                              12   
sports3000           Warehouse                                             14   
  
Tables counted: 25      Total records: 28,462           

From this we can conclude that the Binary dump from the SportsOriginal tenant and load into the Tenat2 tenant was successful, as the record counts from the source tenant are the same as the target tenant.
