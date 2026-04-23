DECLARE @sql NVARCHAR(MAX);

IF COL_LENGTH('CashSales', 'CustomsReferenceNo') IS NOT NULL
   AND COL_LENGTH('CashSales', 'Incoterms') IS NOT NULL
   AND COL_LENGTH('CashSalesDetails', 'Classification') IS NOT NULL
   AND COL_LENGTH('CashSalesDetails', 'TaxExemptDetails') IS NOT NULL
   AND COL_LENGTH('CashSalesDetails', 'TaxExemptNo') IS NOT NULL

BEGIN
    SET @sql = '
            WITH CS AS(
select
     CashSalesCode,
	 CONVERT (VARCHAR(8),CashSalesDate,112) AS DocDate,
	 D.CompanyCode AS Customer,---Debtor Code
	 CS.DebtorName AS CustomerName,
	 CS.CurrencyRate,
	 SP.StaffCode AS Agent,
	 T.Term  AS Term,
	 CONVERT (VARCHAR(8),CS.TaxDate,112) AS TaxDate,
	 CS.ReferenceNo  AS ReferenceNo,
	 CS.Title  AS Description,
	 GLA.GLAccountCode  AS DepositTo,---Receive Account
	 P.ProjectCode  AS Project,
	 SL.LocationCode AS StockLocation,---Master Stock Location
	 CS.IsTaxInclusive,
	 CS.IsPostToAR,
	 S.StockCode,
	 SL2.LocationCode AS ItemStockLocation,---Item Location Code
	 CSD.Classification  AS Classification,
	 CSD.Qty,
	 U.UOMCode,
	 CSD.UnitPrice,
	 CSD.Discount  AS Discount,
	 CSD.Description AS ItemDescription,---Item Description
	 TC.TaxCode  AS TaxCode,
	 CSD.TaxExemptDetails AS TaxExemptionDetails,
	 TRC.TariffCode AS TarrifCode,
	 CSD.TaxExemptNo  AS TaxExemptionNo,
	 ROW_NUMBER() OVER (PARTITION BY CS.CashSalesCode ORDER BY S.StockCode) AS rn
From CashSales CS
Join CashSalesDetails CSD ON CS.id = CSD.CashSalesId
Left Join Debtors D ON CS.DebtorId = D.id
Left Join SalesPersons SP ON CS.SalesPersonId = SP.Id
Left Join Terms T ON CS.TermId = T.Id
Left Join GLAccounts GLA ON CS.ReceiveAccountId = GLA.id
Left Join Projects P ON CS.ProjectId = P.id
Left Join StockLocations SL ON CS.StockLocationId = SL.Id
Join Stocks S ON CSD.StockId = S.id
Left Join UOMs U ON CSD.UOMId = U.id
Left Join StockLocations SL2 ON CSD.StockLocationId = SL2.Id
Left Join TaxCodes TC ON CSD.TaxCodeId = TC.id
Left Join TariffCodes TRC ON CSD.TariffCodeId = TRC.Id
WHERE CS.CashSalesDate >= ''{date_from}'' AND CS.CashSalesDate <= ''{date_to}''
)
SELECT
      CASE WHEN rn= 1 THEN CashSalesCode ELSE'''' END AS DocCode,
	  CASE WHEN rn=1 THEN DocDate ELSE '''' END AS DocDate,
	  CASE WHEN rn=1 THEN Customer ELSE '''' END AS Customer,
	  CASE WHEN rn=1 THEN  CustomerName ELSE '''' END AS CustomerName,
	  CASE WHEN rn = 1 THEN CONVERT(varchar(20), CurrencyRate) ELSE '''' END as CurrencyRate,
	  CASE WHEN rn = 1 THEN Agent ELSE '''' END AS Agent,
	  CASE WHEN rn = 1 THEN Term ELSE '''' END AS Term,
	  CASE WHEN rn = 1 THEN  TaxDate ELSE '''' END AS TaxDate,
	  CASE WHEN rn = 1 THEN ReferenceNo ELSE '''' END AS ReferenceNo,
	  CASE WHEN rn = 1 THEN Description ELSE '''' END AS Description,
	  CASE WHEN rn = 1 THEN DepositTo ELSE '''' END AS DepositTo,
	  CASE WHEN rn = 1 THEN Project ELSE '''' END AS Project,
	  CASE WHEN rn = 1 THEN StockLocation ELSE '''' END AS StockLocation,
	  CASE WHEN rn = 1 THEN CASE WHEN IsTaxInclusive = 1 THEN ''TRUE'' ELSE ''FALSE'' END ELSE '''' END AS IsTaxInclusive,
	  CASE WHEN rn = 1 THEN CASE WHEN IsPostToAR = 1 THEN ''TRUE'' ELSE ''FALSE'' END ELSE '''' END AS IsPostToAR,
	  StockCode AS Stock,
	  ItemStockLocation,
	  Classification,
	  Qty,
	  UOMCode AS UOM,
	  UnitPrice,
	  Discount,
	  ItemDescription,
	  TaxCode,
	  TaxExemptionDetails,
	  TarrifCode,
	  TaxExemptionNo
	  From CS
	  Order By CashSalesCode;
'
END
ELSE
BEGIN
    -- 沒有一些column 就改 JOIN 條件
    SET @sql ='
	            WITH CS AS(
select
     CashSalesCode,
	 CONVERT (VARCHAR(8),CashSalesDate,112) AS DocDate,
	 D.CompanyCode AS Customer,---Debtor Code
	 CS.DebtorName AS CustomerName,
	 CS.CurrencyRate,
	 SP.StaffCode AS Agent,
	 T.Term  AS Term,
	 CONVERT (VARCHAR(8),CS.TaxDate,112) AS TaxDate,
	 CS.ReferenceNo  AS ReferenceNo,
	 CS.Title  AS Description,
	 GLA.GLAccountCode  AS DepositTo,---Receive Account
	 P.ProjectCode  AS Project,
	 SL.LocationCode AS StockLocation,---Master Stock Location
	 CS.IsTaxInclusive,
	 CS.IsPostToAR,
	 S.StockCode,
	 SL2.LocationCode AS ItemStockLocation,---Item Location Code
	 CSD.Qty,
	 U.UOMCode,
	 CSD.UnitPrice,
	 CSD.Discount  AS Discount,
	 CSD.Description AS ItemDescription,---Item Description
	 TC.TaxCode  AS TaxCode,
	 ROW_NUMBER() OVER (PARTITION BY CS.CashSalesCode ORDER BY S.StockCode) AS rn
From CashSales CS
Join CashSalesDetails CSD ON CS.id = CSD.CashSalesId
Left Join Debtors D ON CS.DebtorId = D.id
Left Join SalesPersons SP ON CS.SalesPersonId = SP.Id
Left Join Terms T ON CS.TermId = T.Id
Left Join GLAccounts GLA ON CS.ReceiveAccountId = GLA.id
Left Join Projects P ON CS.ProjectId = P.id
Left Join StockLocations SL ON CS.StockLocationId = SL.Id
Join Stocks S ON CSD.StockId = S.id
Left Join UOMs U ON CSD.UOMId = U.id
Left Join StockLocations SL2 ON CSD.StockLocationId = SL2.Id
Left Join TaxCodes TC ON CSD.TaxCodeId = TC.id
WHERE CS.CashSalesDate >= ''{date_from}'' AND CS.CashSalesDate <= ''{date_to}''
)
SELECT
      CASE WHEN rn= 1 THEN CashSalesCode ELSE'''' END AS DocCode,
	  CASE WHEN rn=1 THEN DocDate ELSE '''' END AS DocDate,
	  CASE WHEN rn=1 THEN Customer ELSE '''' END AS Customer,
	  CASE WHEN rn=1 THEN  CustomerName ELSE '''' END AS CustomerName,
	  CASE WHEN rn = 1 THEN CONVERT(varchar(20), CurrencyRate) ELSE '''' END as CurrencyRate,
	  CASE WHEN rn = 1 THEN Agent ELSE '''' END AS Agent,
	  CASE WHEN rn = 1 THEN Term ELSE '''' END AS Term,
	  CASE WHEN rn = 1 THEN  TaxDate ELSE '''' END AS TaxDate,
	  CASE WHEN rn = 1 THEN ReferenceNo ELSE '''' END AS ReferenceNo,
	  CASE WHEN rn = 1 THEN Description ELSE '''' END AS Description,
	  CASE WHEN rn = 1 THEN DepositTo ELSE '''' END AS DepositTo,
	  CASE WHEN rn = 1 THEN Project ELSE '''' END AS Project,
	  CASE WHEN rn = 1 THEN StockLocation ELSE '''' END AS StockLocation,
	  CASE WHEN rn = 1 THEN CASE WHEN IsTaxInclusive = 1 THEN ''TRUE'' ELSE ''FALSE'' END ELSE '''' END AS IsTaxInclusive,
	  CASE WHEN rn = 1 THEN CASE WHEN IsPostToAR = 1 THEN ''TRUE'' ELSE ''FALSE'' END ELSE '''' END AS IsPostToAR,
	  StockCode AS Stock,
	  ItemStockLocation,
	  Qty,
	  UOMCode AS UOM,
	  UnitPrice,
	  Discount,
	  ItemDescription,
	  TaxCode
	  From CS
	  Order By CashSalesCode;
'
END