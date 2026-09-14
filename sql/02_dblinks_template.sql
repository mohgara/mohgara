-- ============================================================================
-- DB LINK provisioning template — one link per hospital Oracle database.
-- Run as a privileged DBA user against the OASIS_BI reporting database.
-- The ETL package (04_etl_package.sql) resolves the link name dynamically
-- per row of bi_hospital.db_link_name, so links must be named exactly as
-- registered there.
--
-- SECURITY: never hardcode remote passwords in scripts kept in source
-- control. Use a wallet-based connection (recommended) or provision the
-- link interactively and store the credential in Oracle Wallet /
-- OS credential store. The IDENTIFIED BY clause below is illustrative only.
-- ============================================================================

-- Recommended: wallet-based link (no embedded credential)
-- 1) Add a TNS alias + wallet entry for the hospital DB on the OASIS_BI host:
--      mkstore -wrl $TNS_ADMIN/wallet -createCredential HOSP_CMB01_LINK oasis_bi_reader <password>
-- 2) Create the link against the wallet-protected external service:
--
-- CREATE DATABASE LINK HOSP_CMB01_LINK
--   CONNECT TO oasis_bi_reader IDENTIFIED BY VALUES '<from wallet, not plaintext>'
--   USING 'CMB01_TNS_ALIAS';

-- One block per hospital (illustrative — replace TNS alias & link name per row
-- of bi_hospital; keep the remote account read-only and scoped to the
-- reporting views listed in docs/ARCHITECTURE.md, never to base OASIS tables).

-- Coastal Metro Cluster (9 hospitals) -----------------------------------------
-- CREATE DATABASE LINK HOSP_CMB01_LINK CONNECT TO oasis_bi_reader IDENTIFIED BY VALUES '<wallet>' USING 'CMB01_TNS';
-- CREATE DATABASE LINK HOSP_CMB02_LINK CONNECT TO oasis_bi_reader IDENTIFIED BY VALUES '<wallet>' USING 'CMB02_TNS';
-- ... CMB03..CMB09

-- Central Highlands Cluster (7 hospitals) -------------------------------------
-- CREATE DATABASE LINK HOSP_CHL01_LINK CONNECT TO oasis_bi_reader IDENTIFIED BY VALUES '<wallet>' USING 'CHL01_TNS';
-- ... CHL02..CHL07

-- Eastern Valley Cluster (6 hospitals) ----------------------------------------
-- CREATE DATABASE LINK HOSP_EVL01_LINK CONNECT TO oasis_bi_reader IDENTIFIED BY VALUES '<wallet>' USING 'EVL01_TNS';
-- ... EVL02..EVL06

-- Northern Frontier Cluster (5 hospitals) -------------------------------------
-- CREATE DATABASE LINK HOSP_NFR01_LINK CONNECT TO oasis_bi_reader IDENTIFIED BY VALUES '<wallet>' USING 'NFR01_TNS';
-- ... NFR02..NFR05

-- Verify connectivity before registering a hospital as ACTIVE in bi_hospital:
--   SELECT sysdate FROM dual@HOSP_CMB01_LINK;

-- Alternative for restrictive network policies: instead of a raw DB LINK,
-- expose a lightweight summary view on each hospital DB via ORDS
-- (autoREST'd on the OASIS local schema) and have PKG_OASIS_CLUSTER_ETL call
-- APEX_WEB_SERVICE.MAKE_REQUEST against it. Prefer DB LINK when hospitals sit
-- on the same trusted network / VPN mesh, which is the common case for a
-- single-operator hospital network — swap the extraction step in
-- 04_etl_package.sql if a site requires the REST path instead.
