DECLARE @sql NVARCHAR(MAX);

IF COL_LENGTH('PurchaseInvoices', 'CustomsReferenceNo') IS NOT NULL
   AND COL_LENGTH('PurchaseInvoices', 'Incoterms') IS NOT NULL
   AND COL_LENGTH('PurchaseInvoiceDetails', 'Classification') IS NOT NULL
   AND COL_LENGTH('PurchaseInvoiceDetails', 'TaxExemptDetails') IS NOT NULL
   AND COL_LENGTH('PurchaseInvoiceDetails', 'TaxExemptNo') IS NOT NULL

BEGIN
    SET @sql = '
WITH PINV AS (
    SELECT 
        PI.PurchaseInvoiceCode,
        CONVERT(varchar(8), PI.PurchaseInvoiceDate, 112) AS DocDate,
        CONVERT(varchar(8), PI.PostingDate, 112) AS PostDate,
        C.CompanyCode,
        PI.CreditorName,
        PI.CurrencyRate,
        PU.StaffCode,
        DT.Term,
        CONVERT(varchar(8),PI.DueDate, 112) AS DueDate,
        PI.ReferenceNo,
        PI.CreditorDONo,
        PI.CreditorInvNo,
        PJ.ProjectCode,
        SL.LocationCode,
        PI.IsTaxInclusive,
        PI.CustomsReferenceNo,
        PI.Incoterms,
        S.StockCode,
        SL2.LocationCode AS ItemStockLocation,
        PID.Classification,
        PID.Qty,
        U.UOMCode,
        PID.UnitPrice,
        PID.Discount,
        PID.Description AS ItemDescription,
        T.TaxCode,
        PID.TaxExemptDetails,
        PID.TaxExemptNo,
        ROW_NUMBER() OVER (PARTITION BY PI.PurchaseInvoiceCode ORDER BY PID.StockId) AS rn
    FROM PurchaseInvoices PI
    JOIN PurchaseInvoiceDetails PID ON PI.Id = PID.PurchaseInvoiceId
    JOIN Creditors C ON PI.CreditorId = C.Id
    LEFT JOIN Terms DT ON PI.TermId = DT.Id
    LEFT JOIN Projects PJ ON PI.ProjectId = PJ.Id
    LEFT JOIN Purchasers PU ON PI.PurchaserId = PU.Id
    LEFT JOIN StockLocations SL ON PI.StockLocationId = SL.Id
    JOIN Stocks S ON PID.StockId = S.Id
    LEFT JOIN StockLocations SL2 ON PID.StockLocationId = SL2.Id
    JOIN UOMs U ON PID.UOMId = U.Id
    LEFT JOIN TaxCodes T ON PID.TaxCodeId = T.Id
    WHERE PI.PurchaseInvoiceDate >= ''{date_from}''
      AND PI.PurchaseInvoiceDate <= ''{date_to}''
)
SELECT
    CASE WHEN rn = 1 THEN ISNULL(PurchaseInvoiceCode, '''') ELSE '''' END AS DocCode,
    CASE WHEN rn = 1 THEN DocDate ELSE '''' END AS DocDate,
    CASE WHEN rn = 1 THEN PostDate ELSE '''' END AS PostDate,
    CASE WHEN rn = 1 THEN CompanyCode ELSE '''' END AS Supplier,
    CASE WHEN rn =1 THEN CreditorName ELSE ''''END AS BillFrom,
    CASE WHEN rn= 1 THEN CONVERT(varchar(20), CurrencyRate) ELSE '''' END AS CurrencyRate,
    CASE WHEN rn = 1 THEN ISNULL(StaffCode, '''') ELSE '''' END AS Purchaser,
    CASE WHEN rn = 1 THEN ISNULL(Term, '''') ELSE '''' END AS Term,
    CASE WHEN rn = 1 THEN ISNULL(DueDate, '''') ELSE ''''END AS DueDate,
    CASE WHEN rn = 1 THEN ISNULL(ReferenceNo, '''') ELSE '''' END AS ReferenceNo,
    CASE WHEN rn = 1 THEN ISNULL(CreditorDONo, '''') ELSE '''' END AS SupplierDONo,
    CASE WHEN rn = 1 THEN ISNULL(CreditorInvNo, '''') ELSE '''' END AS SupplierInvNo,
    CASE WHEN rn =1 THEN ISNULL(ProjectCode, '''') ELSE '''' END AS Project,
    CASE WHEN rn= 1 THEN ISNULL(LocationCode, '''') ELSE '''' END AS StockLocation,
    CASE WHEN rn = 1 THEN CASE WHEN IsTaxInclusive = 1 THEN ''TRUE'' ELSE ''FALSE'' END ELSE '''' END AS IsTaxInclusive,
    CASE WHEN rn = 1 THEN ISNULL(CustomsReferenceNo, '''') ELSE '''' END AS CustomsRefNo,
    CASE WHEN rn = 1 THEN ISNULL(Incoterms, '''') ELSE '''' END AS Incoterms,
    ISNULL(StockCode, '''') AS Stock,
    ISNULL(ItemStockLocation, '''') AS ItemStockLocation,
    ISNULL(Classification, '''') AS Classification,
    ISNULL(Qty, 0) AS Qty,
    ISNULL(UOMCode, '''') AS UOM,
    ISNULL(UnitPrice, 0) AS UnitPrice,
    ISNULL(Discount, 0) AS Discount,
    ISNULL(ItemDescription, '''') AS ItemDescription,
    ISNULL(TaxCode, '''') AS TaxCode,
    ISNULL(TaxExemptDetails, '''') AS TaxExemptDetails,
    ISNULL(TaxExemptNo, '''') AS TaxExemptNo
FROM PINV
ORDER BY PurchaseInvoiceCode;
'
END
ELSE
BEGIN
    SET @sql ='
WITH PINV AS (
    SELECT 
        PI.PurchaseInvoiceCode,
        CONVERT(varchar(8), PI.PurchaseInvoiceDate, 112) AS DocDate,
        CONVERT(varchar(8), PI.PostingDate, 112) AS PostDate,
        C.CompanyCode,
        PI.CreditorName,
        PI.CurrencyRate,
        PU.StaffCode,
        DT.Term,
        CONVERT(varchar(8),PI.DueDate, 112) AS DueDate,
        PI.ReferenceNo,
        PI.CreditorDONo,
        PI.CreditorInvNo,
        PJ.ProjectCode,
        SL.LocationCode,
        PI.IsTaxInclusive,
        S.StockCode,
        SL2.LocationCode AS ItemStockLocation,
        PID.Qty,
        U.UOMCode,
        PID.UnitPrice,
        PID.Discount,
        PID.Description AS ItemDescription,
        T.TaxCode,
        ROW_NUMBER() OVER (PARTITION BY PI.PurchaseInvoiceCode ORDER BY PID.StockId) AS rn
    FROM PurchaseInvoices PI
    JOIN PurchaseInvoiceDetails PID ON PI.Id = PID.PurchaseInvoiceId
    JOIN Creditors C ON PI.CreditorId = C.Id
    LEFT JOIN Terms DT ON PI.TermId = DT.Id
    LEFT JOIN Projects PJ ON PI.ProjectId = PJ.Id
    LEFT JOIN Purchasers PU ON PI.PurchaserId = PU.Id
    LEFT JOIN StockLocations SL ON PI.StockLocationId = SL.Id
    JOIN Stocks S ON PID.StockId = S.Id
    LEFT JOIN StockLocations SL2 ON PID.StockLocationId = SL2.Id
    JOIN UOMs U ON PID.UOMId = U.Id
    LEFT JOIN TaxCodes T ON PID.TaxCodeId = T.Id
    WHERE PI.PurchaseInvoiceDate >= ''{date_from}'' 
      AND PI.PurchaseInvoiceDate <= ''{date_to}''
)
SELECT
    CASE WHEN rn = 1 THEN ISNULL(PurchaseInvoiceCode, '''') ELSE '''' END AS DocCode,
    CASE WHEN rn = 1 THEN DocDate ELSE '''' END AS DocDate,
    CASE WHEN rn = 1 THEN PostDate ELSE '''' END AS PostDate,
    CASE WHEN rn = 1 THEN CompanyCode ELSE '''' END AS Supplier,
    CASE WHEN rn =1 THEN CreditorName ELSE '''' END AS BillFrom,
    CASE WHEN rn= 1 THEN CONVERT(varchar(20), CurrencyRate) ELSE '''' END AS CurrencyRate,
    CASE WHEN rn = 1 THEN ISNULL(StaffCode, '''') ELSE '''' END AS Purchaser,
    CASE WHEN rn = 1 THEN ISNULL(Term, '''') ELSE '''' END AS Term,
    CASE WHEN rn = 1 THEN ISNULL(DueDate, '''') ELSE '''' END AS DueDate,
    CASE WHEN rn = 1 THEN ISNULL(ReferenceNo, '''') ELSE '''' END AS ReferenceNo,
    CASE WHEN rn = 1 THEN ISNULL(CreditorDONo, '''') ELSE '''' END AS SupplierDONo,
    CASE WHEN rn = 1 THEN ISNULL(CreditorInvNo, '''') ELSE '''' END AS SupplierInvNo,
    CASE WHEN rn =1 THEN ISNULL(ProjectCode, '''') ELSE '''' END AS Project,
    CASE WHEN rn= 1 THEN ISNULL(LocationCode, '''') ELSE '''' END AS StockLocation,
    CASE WHEN rn = 1 THEN CASE WHEN IsTaxInclusive = 1 THEN ''TRUE'' ELSE ''FALSE'' END ELSE '''' END AS IsTaxInclusive,
    ISNULL(StockCode, '''') AS Stock,
    ISNULL(ItemStockLocation, '''') AS ItemStockLocation,
    ISNULL(Qty, 0) AS Qty,
    ISNULL(UOMCode, '''') AS UOM,
    ISNULL(UnitPrice, 0) AS UnitPrice,
    ISNULL(Discount, 0) AS Discount,
    ISNULL(ItemDescription, '''') AS ItemDescription,
    ISNULL(TaxCode, '''') AS TaxCode
FROM PINV
ORDER BY PurchaseInvoiceCode;
';
END