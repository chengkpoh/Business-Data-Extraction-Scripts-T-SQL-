DECLARE @sql NVARCHAR(MAX);

IF COL_LENGTH('Payments', 'UseMultiPayment') IS NOT NULL
BEGIN
    SET @sql = '
WITH GLPV AS (
    SELECT 
        P.PaymentCode,
        P.PaymentDate,
        C.CurrencyCode,
        P.CurrencyRate,
        P.Description,
        P.ReferenceNo,
        G.GLAccountCode AS PaymentBy,
        PJ.ProjectCode,
        P.IsTaxInclusive,
        G2.GLAccountCode AS ItemAccount,
        PD.Description AS ItemDescription,
        PD.NetAmount,
        T.TaxCode,
        ROW_NUMBER() OVER (PARTITION BY P.PaymentCode ORDER BY PD.GLAccountId) AS rn
    FROM Payments P
    JOIN PaymentDetails PD ON P.Id = PD.PaymentId
    JOIN Currencies C ON P.CurrencyId = C.Id
    LEFT JOIN Projects PJ ON P.ProjectId = PJ.Id
    LEFT JOIN TaxCodes T ON PD.TaxCodeId = T.Id
    JOIN GLAccounts G ON P.GLAccountId = G.Id
    JOIN GLAccounts G2 ON PD.GLAccountId = G2.Id
    WHERE P.CreditorId IS NULL
      AND P.PaymentDate >= ''{date_from}''
      AND P.PaymentDate <= ''{date_to}''
      AND (P.UseMultiPayment = 0 OR P.UseMultiPayment IS NULL)
)
SELECT
    CASE WHEN rn = 1 THEN PaymentCode ELSE '''' END AS DocCode,
    CASE WHEN rn = 1 THEN CONVERT(VARCHAR(8), PaymentDate, 112) ELSE '''' END AS DocDate,
    CASE WHEN rn = 1 THEN CurrencyCode ELSE '''' END AS Currency,
    CASE WHEN rn = 1 THEN CONVERT(VARCHAR(20), CurrencyRate) ELSE '''' END AS CurrencyRate,
    CASE WHEN rn = 1 THEN ISNULL(Description, '''') ELSE '''' END AS Description,
    CASE WHEN rn = 1 THEN ReferenceNo ELSE '''' END AS ReferenceNo,
    CASE WHEN rn = 1 THEN PaymentBy ELSE '''' END AS PaymentBy,
    CASE WHEN rn = 1 THEN ISNULL(ProjectCode, '''') ELSE '''' END AS Project,
    CASE 
        WHEN rn = 1 THEN 
            CASE WHEN IsTaxInclusive = 1 THEN ''TRUE'' ELSE ''FALSE'' END
        ELSE ''''
    END AS IsTaxInclusive,
    ItemAccount,
    CASE WHEN ISNULL(ItemDescription, '''') = '''' THEN '''' ELSE ItemDescription END AS ItemDescription,
    NetAmount AS Amount,
    CASE WHEN ISNULL(TaxCode, '''') = '''' THEN '''' ELSE TaxCode END AS TaxCode
FROM GLPV
ORDER BY PaymentCode;';
END
ELSE
BEGIN
    SET @sql = '
WITH GLPV AS (
    SELECT 
        P.PaymentCode,
        P.PaymentDate,
        C.CurrencyCode,
        P.CurrencyRate,
        P.Description,
        P.ReferenceNo,
        G.GLAccountCode AS PaymentBy,
        PJ.ProjectCode,
        P.IsTaxInclusive,
        G2.GLAccountCode AS ItemAccount,
        PD.Description AS ItemDescription,
        PD.NetAmount,
        T.TaxCode,
        ROW_NUMBER() OVER (PARTITION BY P.PaymentCode ORDER BY PD.GLAccountId) AS rn
    FROM Payments P
    JOIN PaymentDetails PD ON P.Id = PD.PaymentId
    JOIN Currencies C ON P.CurrencyId = C.Id
    LEFT JOIN Projects PJ ON P.ProjectId = PJ.Id
    LEFT JOIN TaxCodes T ON PD.TaxCodeId = T.Id
    JOIN GLAccounts G ON P.GLAccountId = G.Id
    JOIN GLAccounts G2 ON PD.GLAccountId = G2.Id
    WHERE P.CreditorId IS NULL
      AND P.PaymentDate >= ''{date_from}''
      AND P.PaymentDate <= ''{date_to}''
)
SELECT
    CASE WHEN rn = 1 THEN PaymentCode ELSE '''' END AS DocCode,
    CASE WHEN rn = 1 THEN CONVERT(VARCHAR(8), PaymentDate, 112) ELSE '''' END AS DocDate,
    CASE WHEN rn = 1 THEN CurrencyCode ELSE '''' END AS Currency,
    CASE WHEN rn = 1 THEN CONVERT(VARCHAR(20), CurrencyRate) ELSE '''' END AS CurrencyRate,
    CASE WHEN rn = 1 THEN ISNULL(Description, '''') ELSE '''' END AS Description,
    CASE WHEN rn = 1 THEN ReferenceNo ELSE '''' END AS ReferenceNo,
    CASE WHEN rn = 1 THEN PaymentBy ELSE '''' END AS PaymentBy,
    CASE WHEN rn = 1 THEN ISNULL(ProjectCode, '''') ELSE '''' END AS Project,
    CASE 
        WHEN rn = 1 THEN 
            CASE WHEN IsTaxInclusive = 1 THEN ''TRUE'' ELSE ''FALSE'' END
        ELSE ''''
    END AS IsTaxInclusive,
    ItemAccount,
    CASE WHEN ISNULL(ItemDescription, '''') = '''' THEN '''' ELSE ItemDescription END AS ItemDescription,
    NetAmount AS Amount,
    CASE WHEN ISNULL(TaxCode, '''') = '''' THEN '''' ELSE TaxCode END AS TaxCode
FROM GLPV
ORDER BY PaymentCode;';
END