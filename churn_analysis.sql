-- ============================================================
--  CUSTOMER CHURN PREDICTION PROJECT
--  Database : SQLite (compatible with MySQL / PostgreSQL)
--  Tables   : customers, contracts, services, support,
--             churn_labels, predictions
--  Views    : v_customer_360, v_churn_by_contract,
--             v_revenue_at_risk
-- ============================================================


-- ────────────────────────────────────────────────────────────
--  SECTION 1 : SCHEMA CREATION
-- ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS customers (
    CustomerID   TEXT    PRIMARY KEY,
    Age          INTEGER NOT NULL,
    Gender       TEXT    CHECK(Gender IN ('Male','Female','Other')),
    Region       TEXT    CHECK(Region IN ('North','South','East','West','Central')),
    JoinDate     TEXT,
    AgeGroup     TEXT,
    IsSenior     INTEGER CHECK(IsSenior IN (0,1))
);

CREATE TABLE IF NOT EXISTS contracts (
    CustomerID      TEXT    PRIMARY KEY,
    Contract        TEXT    CHECK(Contract IN ('Month-to-Month','One Year','Two Year')),
    PaymentMethod   TEXT,
    Tenure_Months   INTEGER CHECK(Tenure_Months >= 0),
    MonthlyCharges  REAL    CHECK(MonthlyCharges >= 0),
    TotalCharges    REAL    CHECK(TotalCharges >= 0),
    ChargePerMonth  REAL,
    ChargeCategory  TEXT,
    IsHighValue     INTEGER CHECK(IsHighValue IN (0,1)),
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID)
);

CREATE TABLE IF NOT EXISTS services (
    CustomerID          TEXT PRIMARY KEY,
    InternetService     TEXT,
    PhoneService        TEXT CHECK(PhoneService IN ('Yes','No')),
    StreamingTV         TEXT,
    TechSupport         TEXT,
    OnlineSecurity      TEXT,
    HasMultipleServices INTEGER,
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID)
);

CREATE TABLE IF NOT EXISTS support (
    CustomerID        TEXT    PRIMARY KEY,
    NumComplaints     INTEGER CHECK(NumComplaints >= 0),
    AvgResponseDays   REAL,
    SatisfactionScore INTEGER CHECK(SatisfactionScore BETWEEN 1 AND 5),
    ComplaintRate     REAL,
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID)
);

CREATE TABLE IF NOT EXISTS churn_labels (
    CustomerID  TEXT    PRIMARY KEY,
    Churn       INTEGER CHECK(Churn IN (0,1)),
    ChurnLabel  TEXT    CHECK(ChurnLabel IN ('Churned','Retained')),
    TenureGroup TEXT,
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID)
);

CREATE TABLE IF NOT EXISTS predictions (
    CustomerID        TEXT  PRIMARY KEY,
    ChurnProbability  REAL  CHECK(ChurnProbability BETWEEN 0 AND 1),
    RiskSegment       TEXT  CHECK(RiskSegment IN ('High Risk','Medium Risk','Low Risk')),
    ModelUsed         TEXT,
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID)
);


-- ────────────────────────────────────────────────────────────
--  SECTION 2 : VIEWS
-- ────────────────────────────────────────────────────────────

-- View 1 : Full Customer 360
CREATE VIEW IF NOT EXISTS v_customer_360 AS
SELECT
    cu.CustomerID, cu.Age, cu.Gender, cu.Region,
    cu.AgeGroup,   cu.IsSenior, cu.JoinDate,
    c.Contract,    c.PaymentMethod, c.Tenure_Months,
    c.MonthlyCharges, c.TotalCharges, c.ChargePerMonth,
    c.ChargeCategory, c.IsHighValue,
    s.InternetService, s.PhoneService, s.StreamingTV,
    s.TechSupport, s.OnlineSecurity, s.HasMultipleServices,
    su.NumComplaints, su.AvgResponseDays,
    su.SatisfactionScore, su.ComplaintRate,
    cl.Churn, cl.ChurnLabel, cl.TenureGroup,
    p.ChurnProbability, p.RiskSegment
FROM customers cu
JOIN contracts    c  ON cu.CustomerID = c.CustomerID
JOIN services     s  ON cu.CustomerID = s.CustomerID
JOIN support      su ON cu.CustomerID = su.CustomerID
JOIN churn_labels cl ON cu.CustomerID = cl.CustomerID
LEFT JOIN predictions p ON cu.CustomerID = p.CustomerID;


-- View 2 : Churn by Contract
CREATE VIEW IF NOT EXISTS v_churn_by_contract AS
SELECT
    c.Contract,
    COUNT(*)                        AS total_customers,
    SUM(cl.Churn)                   AS churned,
    COUNT(*) - SUM(cl.Churn)        AS retained,
    ROUND(AVG(cl.Churn)*100, 2)     AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2) AS avg_monthly_charge,
    ROUND(SUM(CASE WHEN cl.Churn=1
        THEN c.MonthlyCharges ELSE 0 END), 2) AS revenue_at_risk
FROM churn_labels cl
JOIN contracts c ON cl.CustomerID = c.CustomerID
GROUP BY c.Contract;


-- View 3 : Revenue at Risk by Segment
CREATE VIEW IF NOT EXISTS v_revenue_at_risk AS
SELECT
    p.RiskSegment,
    COUNT(*)                            AS total_customers,
    ROUND(AVG(p.ChurnProbability), 3)   AS avg_churn_probability,
    ROUND(AVG(c.MonthlyCharges), 2)     AS avg_monthly_charge,
    ROUND(SUM(c.MonthlyCharges), 2)     AS total_monthly_revenue,
    ROUND(AVG(su.SatisfactionScore), 2) AS avg_satisfaction,
    ROUND(AVG(su.NumComplaints), 2)     AS avg_complaints
FROM predictions p
JOIN contracts c ON p.CustomerID = c.CustomerID
JOIN support su  ON p.CustomerID = su.CustomerID
GROUP BY p.RiskSegment
ORDER BY avg_churn_probability DESC;


-- ────────────────────────────────────────────────────────────
--  SECTION 3 : EDA QUERIES
-- ────────────────────────────────────────────────────────────

-- Q1 : Overall KPIs
SELECT
    COUNT(*)                                                   AS total_customers,
    SUM(cl.Churn)                                              AS total_churned,
    COUNT(*) - SUM(cl.Churn)                                   AS total_retained,
    ROUND(AVG(cl.Churn)*100, 2)                                AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2)                            AS avg_monthly_charge,
    ROUND(SUM(c.MonthlyCharges), 2)                            AS total_monthly_revenue,
    ROUND(SUM(CASE WHEN cl.Churn=1 THEN c.MonthlyCharges
               ELSE 0 END), 2)                                 AS monthly_revenue_lost
FROM churn_labels cl
JOIN contracts c ON cl.CustomerID = c.CustomerID;


-- Q2 : Churn by Contract Type
SELECT
    c.Contract,
    COUNT(*)                        AS total_customers,
    SUM(cl.Churn)                   AS churned,
    ROUND(AVG(cl.Churn)*100, 2)     AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2) AS avg_monthly_charge,
    ROUND(SUM(CASE WHEN cl.Churn=1
        THEN c.MonthlyCharges ELSE 0 END), 2) AS revenue_at_risk
FROM churn_labels cl
JOIN contracts c ON cl.CustomerID = c.CustomerID
GROUP BY c.Contract
ORDER BY churn_rate_pct DESC;


-- Q3 : Churn by Region
SELECT
    cu.Region,
    COUNT(*)                        AS total_customers,
    SUM(cl.Churn)                   AS churned,
    ROUND(AVG(cl.Churn)*100, 2)     AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2) AS avg_monthly_charge
FROM churn_labels cl
JOIN customers cu ON cl.CustomerID = cu.CustomerID
JOIN contracts c  ON cl.CustomerID = c.CustomerID
GROUP BY cu.Region
ORDER BY churn_rate_pct DESC;


-- Q4 : Churn by Internet Service
SELECT
    s.InternetService,
    COUNT(*)                           AS total_customers,
    SUM(cl.Churn)                      AS churned,
    ROUND(AVG(cl.Churn)*100, 2)        AS churn_rate_pct,
    ROUND(AVG(su.SatisfactionScore),2) AS avg_satisfaction
FROM churn_labels cl
JOIN services s ON cl.CustomerID = s.CustomerID
JOIN support su ON cl.CustomerID = su.CustomerID
GROUP BY s.InternetService
ORDER BY churn_rate_pct DESC;


-- Q5 : Satisfaction Score vs Churn
SELECT
    su.SatisfactionScore,
    COUNT(*)                        AS total_customers,
    SUM(cl.Churn)                   AS churned,
    ROUND(AVG(cl.Churn)*100, 2)     AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2) AS avg_monthly_charge
FROM churn_labels cl
JOIN support su  ON cl.CustomerID = su.CustomerID
JOIN contracts c ON cl.CustomerID = c.CustomerID
GROUP BY su.SatisfactionScore
ORDER BY su.SatisfactionScore;


-- Q6 : Churn by Tenure Group
SELECT
    cl.TenureGroup,
    COUNT(*)                        AS total_customers,
    SUM(cl.Churn)                   AS churned,
    ROUND(AVG(cl.Churn)*100, 2)     AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2) AS avg_monthly_charge,
    ROUND(AVG(su.NumComplaints), 2) AS avg_complaints
FROM churn_labels cl
JOIN contracts c ON cl.CustomerID = c.CustomerID
JOIN support su  ON cl.CustomerID = su.CustomerID
GROUP BY cl.TenureGroup
ORDER BY CASE cl.TenureGroup
    WHEN '0-1yr' THEN 1 WHEN '1-2yr' THEN 2
    WHEN '2-4yr' THEN 3 WHEN '4+yr'  THEN 4 END;


-- Q7 : Complaints vs Churn Rate
SELECT
    su.NumComplaints,
    COUNT(*)                    AS total_customers,
    SUM(cl.Churn)               AS churned,
    ROUND(AVG(cl.Churn)*100,2)  AS churn_rate_pct
FROM churn_labels cl
JOIN support su ON cl.CustomerID = su.CustomerID
WHERE su.NumComplaints <= 8
GROUP BY su.NumComplaints
ORDER BY su.NumComplaints;


-- Q8 : Revenue at Risk by Charge Category
SELECT
    c.ChargeCategory,
    COUNT(*)                                              AS total_customers,
    SUM(cl.Churn)                                         AS churned,
    ROUND(AVG(cl.Churn)*100, 2)                           AS churn_rate_pct,
    ROUND(SUM(c.MonthlyCharges), 2)                       AS total_monthly_revenue,
    ROUND(SUM(CASE WHEN cl.Churn=1
        THEN c.MonthlyCharges ELSE 0 END), 2)             AS revenue_at_risk,
    ROUND(SUM(CASE WHEN cl.Churn=1 THEN c.MonthlyCharges
        ELSE 0 END) / SUM(c.MonthlyCharges) * 100, 2)    AS revenue_at_risk_pct
FROM churn_labels cl
JOIN contracts c ON cl.CustomerID = c.CustomerID
GROUP BY c.ChargeCategory
ORDER BY revenue_at_risk DESC;


-- Q9 : Age Group Analysis
SELECT
    cu.AgeGroup,
    COUNT(*)                           AS total_customers,
    SUM(cl.Churn)                      AS churned,
    ROUND(AVG(cl.Churn)*100, 2)        AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2)    AS avg_monthly_charge,
    ROUND(AVG(su.SatisfactionScore),2) AS avg_satisfaction
FROM churn_labels cl
JOIN customers cu ON cl.CustomerID = cu.CustomerID
JOIN contracts c  ON cl.CustomerID = c.CustomerID
JOIN support su   ON cl.CustomerID = su.CustomerID
GROUP BY cu.AgeGroup
ORDER BY cu.AgeGroup;


-- Q10 : Payment Method vs Churn
SELECT
    c.PaymentMethod,
    COUNT(*)                        AS total_customers,
    SUM(cl.Churn)                   AS churned,
    ROUND(AVG(cl.Churn)*100, 2)     AS churn_rate_pct,
    ROUND(AVG(c.MonthlyCharges), 2) AS avg_monthly_charge
FROM churn_labels cl
JOIN contracts c ON cl.CustomerID = c.CustomerID
GROUP BY c.PaymentMethod
ORDER BY churn_rate_pct DESC;


-- Q11 : Region x Contract Cross-Tab Matrix
SELECT
    cu.Region,
    c.Contract,
    COUNT(*)                    AS total_customers,
    SUM(cl.Churn)               AS churned,
    ROUND(AVG(cl.Churn)*100,2)  AS churn_rate_pct
FROM churn_labels cl
JOIN customers cu ON cl.CustomerID = cu.CustomerID
JOIN contracts c  ON cl.CustomerID = c.CustomerID
GROUP BY cu.Region, c.Contract
ORDER BY cu.Region, churn_rate_pct DESC;


-- Q12 : Top 20 Highest Risk Customers
SELECT
    cu.CustomerID,
    cu.Age,
    cu.Region,
    c.Contract,
    c.MonthlyCharges,
    c.Tenure_Months,
    su.SatisfactionScore,
    su.NumComplaints,
    s.InternetService,
    p.ChurnProbability,
    p.RiskSegment
FROM predictions p
JOIN customers cu ON p.CustomerID = cu.CustomerID
JOIN contracts c  ON p.CustomerID = c.CustomerID
JOIN support su   ON p.CustomerID = su.CustomerID
JOIN services s   ON p.CustomerID = s.CustomerID
WHERE p.RiskSegment = 'High Risk'
ORDER BY p.ChurnProbability DESC
LIMIT 20;


-- ────────────────────────────────────────────────────────────
--  SECTION 4 : BUSINESS INTELLIGENCE QUERY (Power BI)
-- ────────────────────────────────────────────────────────────

-- Full summary for Power BI import
SELECT
    cu.Region,
    c.Contract,
    c.ChargeCategory,
    p.RiskSegment,
    COUNT(*)                          AS customers,
    ROUND(SUM(c.MonthlyCharges), 2)   AS total_revenue,
    ROUND(AVG(p.ChurnProbability), 3) AS avg_churn_prob,
    SUM(cl.Churn)                     AS actual_churned,
    ROUND(AVG(su.SatisfactionScore),2) AS avg_satisfaction
FROM predictions p
JOIN customers cu    ON p.CustomerID = cu.CustomerID
JOIN contracts c     ON p.CustomerID = c.CustomerID
JOIN churn_labels cl ON p.CustomerID = cl.CustomerID
JOIN support su      ON p.CustomerID = su.CustomerID
GROUP BY cu.Region, c.Contract, c.ChargeCategory, p.RiskSegment
ORDER BY total_revenue DESC;
