df <- read.csv("/Users/hershoza/Downloads/ViolationsAnalysis.csv",
               check.names = FALSE, stringsAsFactors = FALSE,
               na.strings = c("", "NA"))
df$Violation <- trimws(df$Violation)

to_bool <- function(x) {
  if (is.logical(x)) return(x)
  if (is.numeric(x)) return(x == 1)
  y <- tolower(trimws(x))
  ifelse(is.na(y), NA, y %in% c("true", "1", "1.0"))
}
for (col in c("Has Camera?", "From Tristate?", "Speeds?", "Paid in Full")) {
  df[[col]] <- to_bool(df[[col]])
}

time <- df$`Time (by Decimal)`

cramers_v <- function(tab) {
  chi <- suppressWarnings(chisq.test(tab, correct = FALSE))$statistic
  unname(sqrt(chi / (sum(tab) * (min(dim(tab)) - 1))))
}


# ---- Q1: Did speed cameras keep ticketing after 10 PM, and was that unique to them? ----

camera_violations <- c("PHTO SCHOOL ZN SPEED VIOLATION",
                       "FAILURE TO STOP AT RED LIGHT",
                       "BUS LANE VIOLATION",
                       "MOBILE BUS LANE VIOLATION")

cam <- df[df$Violation %in% camera_violations & time >= 6, ]
cam$Camera <- ifelse(cam$Violation == "PHTO SCHOOL ZN SPEED VIOLATION", "Speed",
                     ifelse(cam$Violation == "FAILURE TO STOP AT RED LIGHT",   "Red light",
                            "Bus lane"))
cam$Window <- ifelse(cam$`Time (by Decimal)` >= 22, "10 PM-12 AM", "6 AM-10 PM")

q1 <- table(cam$Camera, cam$Window)
print(q1)
#>             10 PM-12 AM 6 AM-10 PM
#>   Bus lane            0       1935
#>   Red light          68       1222
#>   Speed            1708      15742

# 1a: Chi-square, all camera types
print(chisq.test(q1))
#>     Pearson's Chi-squared test
#> data:  q1
#> X-squared = 231.82, df = 2, p-value < 2.2e-16
cat("Cramer's V:", round(cramers_v(q1), 3), "\n")
#> Cramer's V: 0.106
print(round(chisq.test(q1)$stdres, 1))
#>             10 PM-12 AM 6 AM-10 PM
#>   Bus lane        -14.2       14.2
#>   Red light        -4.4        4.4
#>   Speed            14.3      -14.3

# 1b: Speed vs. red light (red-light cameras already ran 24/7)
late  <- q1[c("Speed", "Red light"), "10 PM-12 AM"]
total <- rowSums(q1[c("Speed", "Red light"), ])
print(prop.test(late, total))
#>     2-sample test for equality of proportions with continuity
#>     correction
#> data:  late out of total
#> X-squared = 28.04, df = 1, p-value = 1.188e-07
#> alternative hypothesis: two.sided
#> 95 percent confidence interval:
#>  0.03178346 0.05854949
#> sample estimates:
#>     prop 1     prop 2
#> 0.09787966 0.05271318


# ---- Q2: How much money did the first two hours of 24/7 enforcement bring in? ----

nw <- df[df$`Speeds?` & time >= 22, ]

print(colSums(nw[, c("Fine Amount", "Payment Amount", "Amount Due",
                     "Penalty Amount", "Interest Amount", "Reduction Amount")]))
#>      Fine Amount   Payment Amount       Amount Due   Penalty Amount
#>         85400.00         89433.28         19142.80         19325.00
#>  Interest Amount Reduction Amount
#>          6438.06          2586.98
cat("Collected as % of fines:",
    round(100 * sum(nw$`Payment Amount`) / sum(nw$`Fine Amount`), 1), "\n")
#> Collected as % of fines: 104.7
print(table(nw$`Payment Status`))
#>     No balance   Paid in full Partially paid         Unpaid
#>             36           1478             17            177

# 2a: Paired t-test, collected vs. fine per ticket
print(t.test(nw$`Payment Amount`, nw$`Fine Amount`, paired = TRUE))
#>     Paired t-test
#> data:  nw$`Payment Amount` and nw$`Fine Amount`
#> t = 4.1302, df = 1707, p-value = 3.799e-05
#> alternative hypothesis: true mean difference is not equal to 0
#> 95 percent confidence interval:
#>  1.240022 3.482788
#> sample estimates:
#> mean difference
#>        2.361405

# 2b: Paid-in-full rate, night vs. day speed tickets
spd <- df[df$`Speeds?` & !is.na(df$`Paid in Full`), ]
q2 <- table(Night = spd$`Time (by Decimal)` >= 22,
            Paid  = spd$`Paid in Full`)[c("TRUE", "FALSE"), c("TRUE", "FALSE")]
print(q2)
#>        Paid
#> Night    TRUE FALSE
#>   TRUE   1478   194
#>   FALSE 14124  1558
print(prop.test(q2))
#>     2-sample test for equality of proportions with continuity
#>     correction
#> data:  q2
#> X-squared = 4.449, df = 1, p-value = 0.03492
#> alternative hypothesis: two.sided
#> 95 percent confidence interval:
#>  -0.0330589464 -0.0002993244
#> sample estimates:
#>    prop 1    prop 2
#> 0.8839713 0.9006504


# ---- Q3: Are out-of-state plates less likely to pay in full, within the same ticket type? ----

q3 <- df[!is.na(df$`From Tristate?`) & !is.na(df$`Paid in Full`), ]

# 3a: Two-proportion test within each ticket type
for (cam_type in c(FALSE, TRUE)) {
  sub  <- q3[q3$`Has Camera?` == cam_type, ]
  paid <- tapply(sub$`Paid in Full`, sub$`From Tristate?`, sum)[c("TRUE", "FALSE")]
  n    <- table(sub$`From Tristate?`)[c("TRUE", "FALSE")]
  cat(ifelse(cam_type, "\nCamera tickets", "\nHand-written tickets"),
      "(tri-state vs. not tri-state)\n")
  print(prop.test(paid, n, alternative = "greater"))
}
#> Hand-written tickets (tri-state vs. not tri-state)
#>     2-sample test for equality of proportions with continuity
#>     correction
#> data:  paid out of n
#> X-squared = 182.69, df = 1, p-value < 2.2e-16
#> alternative hypothesis: greater
#> 95 percent confidence interval:
#>  0.0601966 1.0000000
#> sample estimates:
#>    prop 1    prop 2
#> 0.9178626 0.8470214
#> Camera tickets (tri-state vs. not tri-state)
#>     2-sample test for equality of proportions with continuity
#>     correction
#> data:  paid out of n
#> X-squared = 729.99, df = 1, p-value < 2.2e-16
#> alternative hypothesis: greater
#> 95 percent confidence interval:
#>  0.1577039 1.0000000
#> sample estimates:
#>    prop 1    prop 2
#> 0.9166806 0.7444983

# 3b: Logistic regression, is the out-of-state gap bigger for camera tickets?
m3 <- glm(paid ~ out_of_state * camera, family = binomial,
          data = data.frame(paid         = as.integer(q3$`Paid in Full`),
                            out_of_state = as.integer(!q3$`From Tristate?`),
                            camera       = as.integer(q3$`Has Camera?`)))
print(summary(m3))
#> Call:
#> glm(formula = paid ~ out_of_state * camera, family = binomial,
#>     data = data.frame(paid = as.integer(q3$`Paid in Full`), out_of_state = as.integer(!q3$`From Tristate?`),
#>         camera = as.integer(q3$`Has Camera?`)))
#> Coefficients:
#>                     Estimate Std. Error z value Pr(>|z|)
#> (Intercept)          2.41365    0.02342 103.051   <2e-16 ***
#> out_of_state        -0.70223    0.05273 -13.318   <2e-16 ***
#> camera              -0.01558    0.03574  -0.436    0.663
#> out_of_state:camera -0.62637    0.07396  -8.469   <2e-16 ***
#> ---
#> Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1
#> (Dispersion parameter for binomial family taken to be 1)
#>     Null deviance: 30811  on 48284  degrees of freedom
#> Residual deviance: 30044  on 48281  degrees of freedom
#> AIC: 30052
#> Number of Fisher Scoring iterations: 5
print(round(exp(cbind(OR = coef(m3), confint.default(m3))), 3))
#>                         OR  2.5 % 97.5 %
#> (Intercept)         11.175 10.673 11.700
#> out_of_state         0.495  0.447  0.549
#> camera               0.985  0.918  1.056
#> out_of_state:camera  0.535  0.462  0.618

b <- coef(m3)
cat("Out-of-state odds ratio, hand-written:", round(exp(b[["out_of_state"]]), 3),
    "| camera:", round(exp(b[["out_of_state"]] + b[["out_of_state:camera"]]), 3), "\n")
#> Out-of-state odds ratio, hand-written: 0.495 | camera: 0.265

# 3c: Out-of-state camera tickets by state (100+ tickets)
oos <- q3[q3$`Has Camera?` & !q3$`From Tristate?`, ]
oos <- oos[oos$State %in% names(which(table(oos$State) >= 100)), ]
q3c <- table(oos$State, oos$`Paid in Full`)
print(round(prop.table(q3c, 1)[, "TRUE"] * 100, 1))
#>   FL   GA   MA   MD   NC   PA   VA
#> 84.1 66.7 86.9 75.2 61.4 69.4 73.1
print(chisq.test(q3c))
#>     Pearson's Chi-squared test
#> data:  q3c
#> X-squared = 66.936, df = 6, p-value = 1.734e-12
cat("Cramer's V:", round(cramers_v(q3c), 3), "\n")
#> Cramer's V: 0.185