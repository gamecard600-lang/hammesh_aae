# Topic-Wise Mapping File Inspection & Summary Report

> [!IMPORTANT]
> **VALIDATION STAGE COMPLETE:** This report presents the structural and data validation of `Master_MCQ_Mapping.xlsx` against the official syllabus (`subjects.json`) and existing application Question Bank. **NO CODE OR DATA CHANGES HAVE BEEN IMPLEMENTED YET.**

## 1. Mapping File Identification & Location

- **File Path:** `C:\Users\hamme\Downloads\Master_MCQ_Mapping.xlsx`
- **File Format:** Microsoft Excel Spreadsheet (.xlsx)
- **Workbook Sheets:** `MASTER_QUESTION_LIST` (7,038 data rows), `TOPIC_WISE_ID_LIST` (190 topic rows), `UNRESOLVED_REVIEW` (149 rows)
- **Secondary Mapping File Found:** `C:\Users\hamme\Downloads\topic_wise_mcq_pyq_id_mapping.md` (Legacy auto-generated Markdown file)

## 2. Mapping Summary Statistics

| Metric | Count / Value | Description |
|---|---:|---|
| **Total BASE Question IDs in Mapping** | **3349** | Unique Base MCQ IDs assigned in Master Mapping |
| **Total PYQ Question IDs in Mapping** | **3274** | Unique PYQ Question IDs assigned in Master Mapping |
| **Total Unique Mapped IDs** | **4547** | Combined unique Question IDs in mapping file |
| **IDs Found in Existing Database** | **4547** | 100% of mapped IDs exist in application database |
| **IDs Missing from Existing Database** | **0** | Zero missing IDs (100% coverage match) |
| **Unmapped Questions in Existing Database** | **0** | Zero unmapped active questions in DB |
| **Duplicate IDs in Mapping Sheet** | **2303** | Question IDs occurring in multiple rows in Excel |
| **IDs Assigned to Multiple Primary Topics** | **1148** | Question IDs mapped to >1 different primary topic |
| **Invalid Subject Names in Mapping** | **4** | Non-technical subjects not in official 14 technical subjects |
| **Invalid Subtopic Names in Mapping** | **24** | Non-technical subtopics not in official 165 subtopics |

## 3. Invalid Subject & Subtopic Names Analysis

The mapping file contains **4 non-technical subject names** and **24 non-technical subtopic names** (from general awareness / aptitude papers) that fall outside the 14 technical subjects and 165 official technical subtopics defined in `subjects.json`:

### Non-Technical Subject Names in File:

- `Reasoning & Data Interpretation`
- `Comprehension`
- `Constitution of India`
- `Quantitative Aptitude`

### Non-Technical Subtopic Names in File (Sample):

- `Parliamentary System`
- `Blood Relation`
- `Interpretation and Inference`
- `Reasoning`
- `Partnership`
- `Arithmetic Reasoning`
- `Simplification and Algebra`
- `Gujarati Comprehension`
- `Arithmetic and Geometric Progression`
- `Fundamental Rights`
- `Average`
- `Time, Speed and Distance`
- `Constitution`
- `Visual Reasoning`
- `Preamble of the Constitution`
- `Judicial System`
- `Comprehension`
- `Problems on Ages`
- `Quant`
- `Fundamental Duties`
- `Profit-Loss`
- `Percentage`
- `English Comprehension`
- `Data Interpretation (Charts, Graphs, Tables)`


## 4. Topic-Wise Sheet vs Master Question List Reconciliation

- **TOPIC_WISE_ID_LIST Sheet:** 190 topic rows providing comma-separated BASE IDs and PYQ IDs.
- **BASE IDs Entries in Topic-Wise Sheet:** 3349 entries (3349 unique Base IDs).
- **PYQ IDs Entries in Topic-Wise Sheet:** 3689 entries (3274 unique PYQ IDs).

## 5. Next Steps & Confirmation Required

> [!NOTE]
> **MULTIPLE MAPPING FILES NOTICE:**
> Two mapping files exist in Downloads:
> 1. `Master_MCQ_Mapping.xlsx` (Primary Excel Workbook - 4,547 unique IDs)
> 2. `topic_wise_mcq_pyq_id_mapping.md` (Legacy Markdown Inventory)
>
> Please confirm if `Master_MCQ_Mapping.xlsx` is the final mapping file to be implemented into the Flutter application architecture.
