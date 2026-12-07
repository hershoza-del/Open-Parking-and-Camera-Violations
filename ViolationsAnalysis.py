#importing libraries and initial csv

import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

df = pd.read_csv("/Users/hershoza/Downloads/Open_Parking_and_Camera_Violations_20261130.csv", low_memory=False)
before = len(df)
df = df[df["Violation"].notna()].copy()

#brief analysis of initial csv

print(df.shape)
print(df.info())
print(df.describe())
print(df.isnull().sum())
print(df.duplicated().sum())

#changing percieved numerical columns to actual numerical columns

money_cols = ["Fine Amount", "Penalty Amount", "Interest Amount", "Reduction Amount",
              "Payment Amount", "Amount Due"]
for col in money_cols:
    df[col] = df[col].astype(str).str.replace(r"[$,]", "", regex=True).astype(float)

#adding new columns and changing others

def to_decimal_hours(t):
    if pd.isna(t) or len(t) < 6:
        return np.nan
    hour, minute, ampm = int(t[:2]), int(t[3:5]), t[5].upper()
    if ampm == "A" and hour == 12:
        hour = 0
    elif ampm == "P" and hour != 12:
        hour += 12
    return round(hour + minute / 60, 4)
df["Time (by Decimal)"] = df["Violation Time"].apply(to_decimal_hours)

camera_types = ["PHTO SCHOOL ZN SPEED VIOLATION", "FAILURE TO STOP AT RED LIGHT",
                "BUS LANE VIOLATION", "MOBILE BUS LANE VIOLATION"]
df["Has Camera?"] = df["Violation"].str.strip().isin(camera_types)

df["From Tristate?"] = df["State"].isin(["NY", "NJ", "CT"]).astype("boolean")
df.loc[df["State"].isin(["99", "GV", "DP"]), "From Tristate?"] = pd.NA

pay, due = df["Payment Amount"], df["Amount Due"]
df["Payment Status"] = np.select(
    [(pay > 0) & (due == 0), (pay > 0) & (due > 0), (pay == 0) & (due > 0), (pay == 0) & (due == 0)],
    ["Paid in full", "Partially paid", "Unpaid", "No balance"],
    default="Check")

df["Paid in Full"] = (df["Payment Status"] == "Paid in full").astype("Int64")
df.loc[df["Payment Status"].isin(["No balance", "Check"]), "Paid in Full"] = pd.NA

df["Agency"] = df["Issuing Agency"].map({
    "TRAFFIC": "Traffic",
    "DEPARTMENT OF TRANSPORTATION": "Transportation",
    "DEPARTMENT OF SANITATION": "Sanitation",
    "POLICE DEPARTMENT": "Police",
}).fillna("Other")

df["Borough"] = df["County"].map({
    "BX": "Bronx", "Bronx": "Bronx",
    "K": "Brooklyn", "BK": "Brooklyn", "Kings": "Brooklyn",
    "NY": "Manhattan", "MN": "Manhattan",
    "Q": "Queens", "QN": "Queens", "Qns": "Queens",
    "ST": "Staten Island", "R": "Staten Island", "Rich": "Staten Island",
})

df["Plate Class"] = df["License Type"].map({"PAS": "Passenger", "COM": "Commercial"}).fillna("Other")
df["Hour"] = df["Time (by Decimal)"].astype(int)

df["Speeds?"] = df["Violation"].str.strip() == "PHTO SCHOOL ZN SPEED VIOLATION"
df["Time Window"] = np.select(
    [df["Time (by Decimal)"] < 6, df["Time (by Decimal)"] < 22],
    ["Overnight (12-6 AM)", "Old hours (6 AM-10 PM)"],
    default="New hours (10 PM-12 AM)")

df["Violation Status"] = df["Violation Status"].fillna("No hearing")

#dropping unnecessary columns from the initial csv

df = df.drop(columns=["Plate", "Issue Date", "Precinct", "Judgment Entry Date", "Summons Image",
                      "License Type", "County", "Issuing Agency"])

#moving summons number to the first column

df.insert(0, "Summons Number", df.pop("Summons Number"))

#where my charts will be saved as a separate folder

folder_name = os.path.join(os.path.expanduser("~"), "open parking/camera violations analysis charts")
os.makedirs(folder_name, exist_ok=True)

def save_path(filename):
    return os.path.join(folder_name, filename)

print(f"Charts will be saved in: {folder_name}")

#exporting the new, cleaned csv

export = df.copy()
for col in ["Has Camera?", "From Tristate?", "Speeds?"]:
    export[col] = export[col].map({True: "true", False: "false"})

export.to_csv("/Users/hershoza/Downloads/ViolationsAnalysis.csv", index=False)
export.to_excel("/Users/hershoza/Downloads/ViolationsAnalysis.xlsx", index=False)

#chart style and shared helpers

BLUE, ORANGE = "#257de0", "#f47230"
TEXT, GRID, GRAY = "#191919", "#e5e5e5", "#b5b5b5"
plt.rcParams.update({
    "font.size": 11, "axes.edgecolor": GRID, "axes.labelcolor": TEXT,
    "xtick.color": TEXT, "ytick.color": TEXT, "axes.spines.top": False,
    "axes.spines.right": False, "axes.titleweight": "bold",
})

HOURS = range(24)
HOUR_TICKS = [0, 3, 6, 9, 12, 15, 18, 21, 23]
HOUR_LABELS = ["12 AM", "3 AM", "6 AM", "9 AM", "12 PM", "3 PM", "6 PM", "9 PM", "11 PM"]
violation = df["Violation"].str.strip()
speeds = df["Speeds?"]
new_window = speeds & (df["Time (by Decimal)"] >= 22)

def by_hour(mask):
    return df.loc[mask, "Hour"].value_counts().reindex(HOURS, fill_value=0)

def finish(fig, filename):
    plt.tight_layout()
    plt.savefig(save_path(filename), dpi=150)
    plt.show()
    plt.close(fig)


#=================== CONTEXT: what was ticketed that day? ===================

#chart 1: top 5 violations by ticket count
top5 = violation.value_counts().head(5).sort_values()
fig, ax = plt.subplots(figsize=(9, 4))
bars = ax.barh(top5.index, top5.values, color=BLUE, height=0.6)
ax.bar_label(bars, labels=[f"{v:,}" for v in top5.values], padding=4, color=TEXT)
ax.set_title("Top 5 violations on August 1, 2022", loc="left")
ax.set_xlabel("Tickets")
ax.xaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"{x:,.0f}"))
ax.xaxis.grid(True, color=GRID); ax.set_axisbelow(True)
finish(fig, "1_context_top5.png")


#=================== Q1: Did speed cameras keep ticketing after 10 PM, and was that unique to them? ===================
#answer: yes. speed cameras held at ~850 tickets/hour after 10 PM; bus-lane cameras stopped,
#and red-light cameras (already 24/7) show the normal overnight pattern

#chart 2: camera tickets by hour, one panel per camera type
cam_types = {
    "School-zone speed": violation == "PHTO SCHOOL ZN SPEED VIOLATION",
    "Red light": violation == "FAILURE TO STOP AT RED LIGHT",
    "Bus lane (fixed + mobile)": violation.isin(["BUS LANE VIOLATION", "MOBILE BUS LANE VIOLATION"]),
}
fig, axes = plt.subplots(1, 3, figsize=(14, 4.2))
for ax, (name, mask) in zip(axes, cam_types.items()):
    counts = by_hour(mask)
    ax.bar(counts.index, counts.values, color=BLUE if name.startswith("School") else GRAY, width=0.8)
    ax.axvspan(21.5, 23.5, color=GRID, alpha=0.6, zorder=0)
    ax.set_title(f"{name} (n={int(mask.sum()):,})", loc="left", fontsize=11)
    ax.set_xticks([0, 6, 12, 18, 23], ["12 AM", "6 AM", "12 PM", "6 PM", "11 PM"])
    ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"{x:,.0f}"))
    ax.yaxis.grid(True, color=GRID); ax.set_axisbelow(True)
axes[0].set_ylabel("Tickets per hour")
fig.suptitle("Camera tickets by hour and camera type, August 1, 2022 (10 PM-12 AM is shaded)",
             x=0.01, ha="left", fontweight="bold")
finish(fig, "2_Q1_camera_types_by_hour.png")


#=================== Q2: How much money did the first two hours of 24/7 enforcement bring in? ===================
#answer: $85,400 in fines issued, $89,433 collected (incl. late penalties), $19,143 still owed

#chart 3: the new window's money, fines issued vs. collected vs. still owed
nw = df[new_window]
issued, collected, owed = nw["Fine Amount"].sum(), nw["Payment Amount"].sum(), nw["Amount Due"].sum()
status = nw["Payment Status"].value_counts()
print(f"New window: ${issued:,.0f} issued, ${collected:,.0f} collected, ${owed:,.0f} still owed")

fig, ax = plt.subplots(figsize=(8, 5))
bars = ax.bar(["Fines issued", "Collected\n(incl. penalties + interest)", "Still owed"],
              [issued, collected, owed], color=[GRAY, BLUE, ORANGE], width=0.55)
ax.bar_label(bars, labels=[f"${v:,.0f}" for v in [issued, collected, owed]], padding=4, color=TEXT)
ax.text(0.99, 0.97,
        f"{len(nw):,} tickets: {status.get('Paid in full', 0):,} paid in full, "
        f"{status.get('Unpaid', 0):,} unpaid,\n{status.get('Partially paid', 0):,} partially paid, "
        f"{status.get('No balance', 0):,} dismissed or reduced to $0",
        transform=ax.transAxes, ha="right", va="top", fontsize=9, color=TEXT)
ax.set_ylim(0, max(issued, collected) * 1.3)
ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"${x/1e3:,.0f}K"))
ax.set_ylabel("Dollars")
ax.set_title("Speed-camera tickets from 10 PM-12 AM: fines issued vs. collected\n"
             "(payments as of the file's export date)", loc="left")
ax.yaxis.grid(True, color=GRID); ax.set_axisbelow(True)
finish(fig, "3_Q2_revenue_new_window.png")


#=================== Q3: Are out-of-state plates less likely to pay in full, within the same ticket type? ===================
#answer: yes, and the gap is bigger for camera tickets (74.4% vs. 91.7%) than hand-written (84.7% vs. 91.8%)

#chart 4: paid-in-full rate by plate origin, within each ticket type
q3 = df.dropna(subset=["From Tristate?", "Paid in Full"]).copy()
q3["Has Camera?"] = q3["Has Camera?"].astype(bool)
q3["From Tristate?"] = q3["From Tristate?"].astype(bool)
g = q3.groupby(["Has Camera?", "From Tristate?"])["Paid in Full"].agg(["mean", "size"])

fig, ax = plt.subplots(figsize=(8, 5))
x = np.arange(2)
for offset, tri, c, lab in [(-0.18, True, BLUE, "Tri-state (NY / NJ / CT)"), (0.18, False, ORANGE, "Not tri-state")]:
    vals = [g.loc[(cam, tri)] for cam in [False, True]]
    bars = ax.bar(x + offset, [v["mean"] * 100 for v in vals], width=0.36, color=c, label=lab)
    ax.bar_label(bars, labels=[f"{v['mean']*100:.1f}%\n(n={int(v['size']):,})" for v in vals],
                 padding=3, fontsize=9, color=TEXT)
ax.set_xticks(x, ["Hand-written tickets", "Camera tickets"])
ax.set_ylim(0, 112)
ax.set_ylabel("Paid in full (%)")
ax.set_title("Paid-in-full rate by plate origin within each ticket type", loc="left")
ax.legend(frameon=False, loc="lower center", ncol=2, bbox_to_anchor=(0.5, -0.25))
ax.yaxis.grid(True, color=GRID); ax.set_axisbelow(True)
finish(fig, "4_Q3_origin_by_type.png")


#=================== EPILOGUE: what happened after August 1? ===================
#published NYC DOT / Streetsblog figures, not from this dataset

#chart 5: what happened after August 1, 2022 (published NYC DOT / Streetsblog figures)
#the one-day dataset can't show this, so these numbers come from outside reports
after = [
    ("Monthly speed tickets, Sep vs. Aug 2022", -12, "Streetsblog, Mar 2023"),
    ("Speed tickets after one year (vs. Aug 2022)", -30, "NYC DOT, Aug 2023"),
    ("Overnight + weekend tickets after two years", -40, "NYC DOT report, 2024"),
    ("Overnight + weekend deaths in camera zones, year one", -25, "NYC DOT, Aug 2023"),
    ("Overnight + weekend injuries vs. zones without cameras", -9, "NYC DOT report, 2024"),
]
labels = [a[0] for a in after][::-1]
values = [-a[1] for a in after][::-1]
sources = [a[2] for a in after][::-1]
colors = [ORANGE if "deaths" in l or "injuries" in l else BLUE for l in labels]

fig, ax = plt.subplots(figsize=(10, 4.8))
bars = ax.barh(labels, values, color=colors, height=0.6)
for b, v, s in zip(bars, values, sources):
    ax.text(v + 0.8, b.get_y() + b.get_height() / 2, f"-{v}%  ({s})",
            ha="left", va="center", fontsize=9, color=TEXT)
ax.set_xlim(0, 62)
ax.set_xlabel("Reported decrease (%)")
ax.set_title("What changed after 24/7 speed cameras\n(blue = tickets, orange = safety)", loc="left")
ax.xaxis.grid(True, color=GRID); ax.set_axisbelow(True)
finish(fig, "5_epilogue_after_24_7.png")


