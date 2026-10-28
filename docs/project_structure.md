# Project structure

```text
olist-ecommerce-analysis/
├── README.md
├── .gitignore
├── data/
│   ├── README.md
│   ├── raw/              # 9 original CSV files; not modified
│   ├── processed/        # cleaned or MySQL-compatible copies
│   └── exports/          # analytical exports from MySQL
├── sql/                  # schema, loading, validation and analysis
├── python/               # reusable Python scripts and notebooks
│   └── notebooks/
├── powerbi/              # Power BI files, specifications and screenshots
│   └── screenshots/
├── docs/                 # scope, dictionary, ETL and diagrams
└── reports/              # findings and final report
```

## Work sequence

First, validate the data and relationships in MySQL. Then export the consolidated analytical dataset to `data/exports/`. Python uses that export for exploratory analysis and visualizations. Power BI uses the analytical dataset or an equivalent view. Final findings are documented in `reports/` and summarized in the README.

## Repository policy

Raw datasets, local databases, ZIP files, credentials and large Power BI files remain local unless they are intentionally selected for publication. The public repository should contain reproducible scripts, documentation, lightweight screenshots and representative outputs.
