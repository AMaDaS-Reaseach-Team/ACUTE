# ACUTE: connectivity-based agglomerative clustering via topological relations

Code and data for the experiments in the manuscript
**"A Connectivity-Based Perspective on Agglomerative Clustering via Topological Relations"** (under review).

The experiments compare the two versions of ACUTE (**A**gglomerative **C**lustering **U**sing **T**opological relations **E**ffectively), ACUTE 2016 and ACUTE 2023, with k-means, DBSCAN, HDBSCAN and Ward agglomerative clustering on nine biomedical datasets. The metrics are clustering accuracy (ACC), precision (P), error rate (ER), ARI, NMI, the Silhouette coefficient and runtime. The repository also includes an analysis of how sensitive ACUTE 2023 is to `MinPts`.

## Repository structure

```
.
├── data/                        # datasets (Breast Cancer is loaded from scikit-learn)
├── notebooks/
│   ├── 01_acute2016.ipynb       # ACUTE 2016: Table 3, chart_1
│   ├── 02_acute2023.ipynb       # ACUTE 2023: Table 3, chart_4 (MinPts sensitivity)
│   ├── 03_kmeans_dbscan.ipynb   # k-means and DBSCAN: Table 3, chart_2, chart_3
│   ├── 04_hdbscan.ipynb         # HDBSCAN: Table 3
│   └── 05_agglomerative.ipynb   # Agglomerative (Ward): Table 3
├── results/                     # CSV outputs written by the notebooks
│   └── figures/                 # figures written by the notebooks
├── requirements.txt
└── run_all.sh                   # runs every notebook and records the software environment
```

## Datasets

| Dataset | File | Samples | Features | Classes | Source | Label and preprocessing |
|---|---|---:|---:|---:|---|---|
| Diabetes | `data/diabetes.csv` | 768 | 8 | 2 | [Kaggle](https://www.kaggle.com/datasets/uciml/pima-indians-diabetes-database) | `Outcome` |
| Heart Disease | `data/heart_disease.csv` | 1025 | 13 | 2 | [Kaggle](https://www.kaggle.com/datasets/johnsmith88/heart-disease-dataset) | `target`; used as distributed, duplicate records included |
| Breast Cancer | `sklearn.datasets.load_breast_cancer` | 569 | 30 | 2 | [UCI 17](https://archive.ics.uci.edu/dataset/17) | `target` |
| Fetal Health | `data/fetal_health.csv` | 2126 | 21 | 3 | [Kaggle](https://www.kaggle.com/datasets/andrewmvd/fetal-health-classification) | `fetal_health` |
| Parkinson | `data/parkinsons.csv` | 195 | 22 | 2 | [UCI 174](https://archive.ics.uci.edu/dataset/174) | `status`; column `name` dropped |
| AIDS | `data/aids_clinicaltrial.csv` | 2139 | 23 | 2 | [Kaggle](https://www.kaggle.com/datasets/tanshihjen/aids-clinical-trials) | `label` |
| Heart Failure | `data/heart_failure_clinical_records.csv` | 1320 | 12 | 2 | [Kaggle](https://www.kaggle.com/datasets/aadarshvelu/heart-failure-prediction-clinical-records) | `DEATH_EVENT`; duplicate rows removed (5000 → 1320) |
| Thyroid | `data/thyroidDF.csv` | 4656 | 26 | 3 | [Kaggle](https://www.kaggle.com/datasets/emmanuelfwerr/thyroid-disease-data) | `target` mapped to 3 classes (`-` negative, `A`–`D` hyperthyroid, `E`–`H` hypothyroid; other and compound codes dropped); `TBG`, `patient_id` and `*_measured` dropped; rows with missing values or `age > 120` removed; `t`/`f` → 1/0; `referral_source` one-hot encoded |
| Lung Cancer | `data/lung_cancer.csv` | 309 | 15 | 2 | [Kaggle](https://www.kaggle.com/datasets/mysarahmadbhat/lung-cancer) | `LUNG_CANCER` (YES/NO → 1/0); `GENDER` M/F → 1/0 |

All features are min–max scaled before clustering, and Euclidean distance is used throughout. The reference labels are used only for evaluation and for the label-informed radius selection of ACUTE (see below).

The CSV files are included only so the experiments can be reproduced. They remain subject to the terms of their original sources.

## Installation

Python 3.11 or later is required for the pinned package versions.

```bash
git clone https://github.com/AMaDaS-Reaseach-Team/ACUTE.git
cd ACUTE
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Reproducing the experiments

```bash
bash run_all.sh
```

The script executes the five notebooks in order, in place. It writes every CSV file to `results/` and every figure to `results/figures/`, and it records the platform and package versions in `results/environment.txt`. You can also open and run each notebook from the `notebooks/` folder, since all paths are relative to that folder.

| Manuscript item | Notebook | Output |
|---|---|---|
| Table 3, ACUTE 2016 | `01_acute2016.ipynb` | `results/acute2016_results.csv` |
| Table 3, ACUTE 2023 | `02_acute2023.ipynb` | `results/acute2023_results.csv` |
| Table 3, k-means and DBSCAN | `03_kmeans_dbscan.ipynb` | `results/kmeans_nine_datasets_results.csv`, `results/dbscan_nine_datasets_results.csv` |
| Table 3, HDBSCAN | `04_hdbscan.ipynb` | `results/hdbscan_nine_datasets_results.csv` |
| Table 3, Agglomerative | `05_agglomerative.ipynb` | `results/agglomerative_nine_datasets_results.csv` |
| ACC-based radius selection for ACUTE 2016 (`chart_1`) | `01_acute2016.ipynb` | `results/figures/chart_1.png` |
| Silhouette analysis for k-means (`chart_2`) | `03_kmeans_dbscan.ipynb` | `results/figures/chart_2.png` |
| Parameter selection for DBSCAN (`chart_3`) | `03_kmeans_dbscan.ipynb` | `results/figures/chart_3.png` |
| `MinPts` sensitivity of ACUTE 2023 (`chart_4`) | `02_acute2023.ipynb` | `results/figures/chart_4.png`, `results/acute2023_minpts_sweep.csv` |

Every method is deterministic (k-means uses a fixed `random_state`), so repeated runs with the versions in `requirements.txt` give the same metric values. Runtimes depend on the hardware and include the parameter search.

## Experimental protocol

**Baselines** (parameters selected without labels):

- **k-means:** `k ∈ {2, …, 10}`, k-means++ initialisation, `n_init = 10`, `random_state = 42`. The value of `k` that maximises the Silhouette coefficient is used.
- **DBSCAN:** `eps ∈ {0.1, 0.2, …, 3.0}` and `min_samples ∈ {3, 5, 7, 10, 15, 20}`. Only configurations with 2–20 clusters and at most 50% noise are kept. Among them, the one that maximises the Silhouette coefficient computed on the non-noise points is selected.
- **HDBSCAN** (`sklearn.cluster.HDBSCAN`): `min_cluster_size ∈ {5, 10, 15, 20, 30, 50}` and `min_samples ∈ {3, 5, 7, 10, 15, 20}`, with the same filters as DBSCAN. The selection criterion is the Silhouette of the non-noise points weighted by the fraction of non-noise points, so noise points contribute 0.
- **Agglomerative:** Ward linkage, `k ∈ {2, …, 10}` selected by the Silhouette coefficient.

**ACUTE** (radius selected with the reference labels):

- **ACUTE 2016:** a common radius `r` is scanned from 0.1 in steps of 0.1. For each `r`, clusters are formed in a single pass over the points: each point that is not yet assigned forms a cluster together with every unassigned point within distance `2r` of it (meet or overlap). Singletons are labelled as noise. The scan stops at the first decrease in ACC.
- **ACUTE 2023:** radii start at 0.1 and grow in steps of 0.1 for points that are not frozen. Overlap (strong) and meet (weak) relations between balls are tested with a tolerance of `1e-9`. `MinPts = 3` serves both as the core condition and as the minimum cluster size. Points that are frozen by a meet relation are resolved after the expansion. The expansion stops at the first decrease in ACC. The sensitivity analysis repeats the run for `MinPts = 2, …, 10`.

**Evaluation:**

- Clusters are matched one-to-one to classes with the Hungarian algorithm, and noise (label `-1`) is never matched.
- ACC = TP / N, P = TP / (TP + FP) and ER = FP / N. Samples in unmatched clusters and noise points count as errors but not as false positives.
- ARI and NMI treat noise as a separate cluster.
- The Silhouette coefficient is computed on non-noise points when there are at least two clusters; otherwise it is reported as "–".

## Software environment

`run_all.sh` writes the operating system, CPU, memory and the versions of Python, NumPy, SciPy, scikit-learn, pandas and Matplotlib used for a run to `results/environment.txt`.

## Citation

The manuscript is under review. Citation details will be added once it is published.
