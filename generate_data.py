import numpy as np
import pandas as pd


SEED = 42
OUTPUT_FILE = "target_company_data.csv"
ROW_COUNT = 8000


def main():
    rng = np.random.default_rng(SEED)

    customer_ids = np.arange(1, 301)
    customer_names = {
        customer_id: f"Customer {customer_id:03d}"
        for customer_id in customer_ids
    }

    # Five strategic accounts receive a large share of generated transactions.
    top_customer_ids = np.array([291, 292, 293, 294, 295])
    # Customers 1-40 buy in 2024 but are excluded from the 2025 customer pool.
    churn_customer_ids = np.arange(1, 41)

    regions = np.array(["North", "South", "East", "West", "Central"])
    categories = np.array(["Software", "Hardware", "Services", "Consumables", "Support"])
    category_probabilities = np.array([0.24, 0.21, 0.20, 0.20, 0.15])

    start = pd.Timestamp("2024-01-01")
    end = pd.Timestamp("2025-12-31")
    day_range = (end - start).days
    invoice_dates = start + pd.to_timedelta(
        rng.integers(0, day_range + 1, size=ROW_COUNT), unit="D"
    )

    selected_customers = np.empty(ROW_COUNT, dtype=int)
    for index, invoice_date in enumerate(invoice_dates):
        if invoice_date.year == 2025:
            eligible_ids = np.concatenate([top_customer_ids, np.arange(41, 291)])
        else:
            eligible_ids = customer_ids

        weights = np.ones(len(eligible_ids), dtype=float)
        top_positions = np.isin(eligible_ids, top_customer_ids)
        weights[top_positions] = 8.0
        weights /= weights.sum()
        selected_customers[index] = rng.choice(eligible_ids, p=weights)

    selected_regions = rng.choice(
        regions,
        size=ROW_COUNT,
        p=[0.22, 0.20, 0.21, 0.22, 0.15],
    )
    selected_categories = rng.choice(
        categories,
        size=ROW_COUNT,
        p=category_probabilities,
    )

    quantities = rng.integers(1, 7, size=ROW_COUNT)
    top_mask = np.isin(selected_customers, top_customer_ids)
    quantities[top_mask] = rng.integers(8, 16, size=top_mask.sum())

    unit_prices = np.round(rng.uniform(25, 750, size=ROW_COUNT), 2)
    discounts = np.round(
        rng.choice(
            [0.00, 0.05, 0.10, 0.15, 0.20, 0.25],
            size=ROW_COUNT,
            p=[0.20, 0.22, 0.23, 0.18, 0.12, 0.05],
        ),
        2,
    )

    revenue = np.round(quantities * unit_prices * (1 - discounts), 2)

    # Scale strategic-account quantities so the top five contribute approximately 40% of revenue.
    top_revenue = revenue[top_mask].sum()
    current_share = top_revenue / revenue.sum()
    quantity_scale = 0.40 / current_share
    quantities[top_mask] = np.maximum(
        1,
        np.round(quantities[top_mask] * quantity_scale).astype(int),
    )
    revenue = np.round(quantities * unit_prices * (1 - discounts), 2)

    # Consumables are modeled with lower gross margins than the other categories.
    margin_ranges = {
        "Software": (0.38, 0.48),
        "Hardware": (0.25, 0.35),
        "Services": (0.42, 0.55),
        "Consumables": (0.12, 0.20),
        "Support": (0.35, 0.45),
    }
    gross_margins = np.empty(ROW_COUNT)
    for category in categories:
        category_mask = selected_categories == category
        low_margin, high_margin = margin_ranges[category]
        gross_margins[category_mask] = rng.uniform(
            low_margin,
            high_margin,
            size=category_mask.sum(),
        )

    cost = np.round(revenue * (1 - gross_margins), 2)
    profit = np.round(revenue - cost, 2)

    invoice_ids = [f"INV{i:06d}" for i in range(1, ROW_COUNT + 1)]
    data = pd.DataFrame({
        "invoice_id": invoice_ids,
        "invoice_date": invoice_dates,
        "customer_id": selected_customers,
        "customer_name": [
            customer_names[customer_id] for customer_id in selected_customers
        ],
        "region": selected_regions,
        "product_category": selected_categories,
        "quantity": quantities,
        "unit_price": unit_prices,
        "discount": discounts,
        "revenue": revenue,
        "cost": cost,
        "profit": profit,
    })

    # Add 1% exact duplicate invoice rows (80 of 8000).
    duplicate_count = int(ROW_COUNT * 0.01)
    for duplicate_index in range(ROW_COUNT - duplicate_count, ROW_COUNT):
        source_index = duplicate_index - (ROW_COUNT - duplicate_count)
        data.loc[duplicate_index] = data.loc[source_index].copy()

    # Deliberately introduce about 1% missing customer names.
    missing_name_indices = rng.choice(
        ROW_COUNT,
        size=duplicate_count,
        replace=False,
    )
    data.loc[missing_name_indices, "customer_name"] = np.nan

    # Add a few negative quantities to represent returns or erroneous entries.
    negative_quantity_indices = rng.choice(
        ROW_COUNT,
        size=20,
        replace=False,
    )
    data.loc[negative_quantity_indices, "quantity"] = -rng.integers(
        1,
        6,
        size=20,
    )

    # Add a few revenue inconsistencies that no longer match the formula.
    mismatch_indices = rng.choice(
        np.setdiff1d(np.arange(ROW_COUNT), negative_quantity_indices),
        size=30,
        replace=False,
    )
    mismatched_revenue = np.round(
        data.loc[mismatch_indices, "revenue"].to_numpy()
        * rng.uniform(0.80, 1.20, size=30),
        2,
    )
    data.loc[mismatch_indices, "revenue"] = mismatched_revenue
    data.loc[mismatch_indices, "cost"] = np.round(
        mismatched_revenue * rng.uniform(0.70, 0.92, size=30),
        2,
    )
    data.loc[mismatch_indices, "profit"] = np.round(
        data.loc[mismatch_indices, "revenue"].to_numpy()
        - data.loc[mismatch_indices, "cost"].to_numpy(),
        2,
    )

    data["invoice_date"] = pd.to_datetime(data["invoice_date"]).dt.strftime("%Y-%m-%d")
    data.to_csv(OUTPUT_FILE, index=False)

    top_share = data.loc[
        data["customer_id"].isin(top_customer_ids),
        "revenue",
    ].sum() / data["revenue"].sum()
    print(f"Created {OUTPUT_FILE} with {len(data)} rows.")
    print(f"Top five customer revenue share: {top_share:.1%}")


if __name__ == "__main__":
    main()