--- Verificare che DimProduct.ProductKey sia una chiave primaria
--- Non contenga valori NULL --- Non contenga duplicati --- Identifichi univocamente ogni riga

--- Query SQL per verificare unicità + non null --- Se la query non restituisce righe, allora ProductKey è univoco.

SELECT ProductKey, COUNT(*) AS Cnt
FROM DimProduct
GROUP BY ProductKey
HAVING COUNT(*) > 1;

--- Verifica valori NULL --- Se il risultato è 0, allora il campo è NOT NULL.

SELECT COUNT(*) AS NullCount
FROM DimProduct
WHERE ProductKey IS NULL;

--- Verificare che SalesOrderNumber + SalesOrderLineNumber sia una PK
--- La chiave primaria composta deve essere: univoca nella combinazione dei due campi , senza NULL in nessuno dei due campi
--- Se non restituisce righe la combinazione è univoca.

SELECT SalesOrderNumber, SalesOrderLineNumber, COUNT(*) AS Cnt
FROM FactResellerSales
GROUP BY SalesOrderNumber, SalesOrderLineNumber
HAVING COUNT(*) > 1;

--- Query per verificare NULL --- Se entrambi = 0 allora la combinazione può essere PK.

SELECT
    (SELECT COUNT(*) FROM FactResellerSales WHERE SalesOrderNumber IS NULL) AS NullSON,
    (SELECT COUNT(*) FROM FactResellerSales WHERE SalesOrderLineNumber IS NULL) AS NullSOLN;

--- Contare il numero di transazioni (SalesOrderLineNumber) per giorno dal 1/1/2020

SELECT   OrderDate, COUNT(*) AS NumeroTransazioni
FROM FactResellerSales
WHERE OrderDate >= '2020-01-01'
GROUP BY OrderDate
ORDER BY OrderDate;

--- Fatturato totale, quantità totale e prezzo medio per prodotto dal 1/1/2020
--- Richiede join tra: FactResellerSales - DimProduct

SELECT 
    p.EnglishProductName AS NomeProdotto,
    SUM(f.SalesAmount) AS FatturatoTotale,
    SUM(f.OrderQuantity) AS QuantitaTotaleVenduta,
    AVG(f.UnitPrice) AS PrezzoMedioVendita
FROM FactResellerSales f
JOIN DimProduct p 
    ON f.ProductKey = p.ProductKey
WHERE f.OrderDate >= '2020-01-01'
GROUP BY p.EnglishProductName
ORDER BY FatturatoTotale DESC;

--- Fatturato totale e quantità totale venduta per Categoria Prodotto
--- Quindi servono 3 join: FactResellerSales + DimProduct (ProductKey) --- DimProduct + DimProductSubcategory (ProductSubcategoryKey) --- DimProductSubcategory + DimProductCategory (ProductCategoryKey)

SELECT 
    pc.EnglishProductCategoryName AS CategoriaProdotto,
    SUM(f.SalesAmount) AS FatturatoTotale,
    SUM(f.OrderQuantity) AS QuantitaTotaleVenduta
FROM FactResellerSales f
JOIN DimProduct p 
    ON f.ProductKey = p.ProductKey
JOIN DimProductSubcategory ps 
    ON p.ProductSubcategoryKey = ps.ProductSubcategoryKey
JOIN DimProductCategory pc 
    ON ps.ProductCategoryKey = pc.ProductCategoryKey
GROUP BY pc.EnglishProductCategoryName
ORDER BY FatturatoTotale DESC;

--- Fatturato totale per città (DimGeography.City) dal 1/1/2020, solo città > 60K
/*Perché FactResellerSales non contiene direttamente la città. La relazione è: FactResellerSales.BusinessEntityID + DimReseller.BusinessEntityID
DimReseller.GeographyKey + DimGeography.GeographyKey */

SELECT 
    g.City AS Citta,
    SUM(f.SalesAmount) AS FatturatoTotale
FROM FactResellerSales f
JOIN DimReseller r 
    ON f.ResellerKey = r.ResellerKey
JOIN DimGeography g 
    ON r.GeographyKey = g.GeographyKey
WHERE f.OrderDate >= '2020-01-01'
GROUP BY g.City
HAVING SUM(f.SalesAmount) > 60000
ORDER BY FatturatoTotale DESC;


