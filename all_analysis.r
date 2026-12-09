---
title: "ED visits in Stockholm by age group and sex, 2016–2035"
subtitle: Observed rates, projections, and sensitivity analysis (data up to 2025)
date: "`r format(Sys.Date(), '%d %B %Y')`"
output:
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
    latex_engine: xelatex
    fig_caption: true
  html_document:
    toc: true
    toc_depth: '2'
    df_print: paged
geometry: margin=2cm
header-includes:
- \usepackage{float}
- \floatplacement{figure}{H}
---

```{r setup, include=FALSE}
fig_dir <- "figures"
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
knitr::opts_chunk$set(echo = FALSE, message = FALSE, warning = FALSE,
                      fig.path = file.path(fig_dir, ""), dev = "png", dpi = 600,
                      fig.align = "center", fig.pos = "H",
                      fig.width = 6.85, fig.height = 4.33)
pkgs <- c("ggplot2", "knitr", "kableExtra")
for (p in pkgs) if (!requireNamespace(p, quietly = TRUE)) install.packages(p)
for (loc in c("en_US.UTF-8", "C.UTF-8"))
  if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break
library(ggplot2)
library(knitr)
library(kableExtra)
```

```{r input-data}
## Visits: Socialstyrelsen statistikdatabas, "Väntetider och besök vid
## sjukhusbundna akutmottagningar", Stockholm, all visits (extracted 2026-11-11).
## The youngest age band in the source is 19-34.
## Population: Statistics Sweden (SCB), Statistikdatabasen, Stockholm county, 31 December:
## 2016-2024 observed (BE0101N1), 2025 observed (000008HY),
## 2026-2035 projection by sex (000005RC, 2024 projection).
last_obs <- 2025 # last observed year
ref_obs <- 2022 # start year for observed % change
years <- 2016:2035

age_labels <- c("20_34" = "20–34 years", "35_49" = "35–49 years",
                "50_64" = "50–64 years", "65_79" = "65–79 years",
                "80+" = "80+ years")

# ED visits 2016-2025, both sexes
visits <- list(
  "20_34" = c(103618, 96287, 79071, 73390, 59355, 58370, 58518, 58718, 60924, 60646),
  "35_49" = c(91195, 85139, 72437, 67521, 59553, 57614, 56514, 58092, 60211, 60459),
  "50_64" = c(94529, 92723, 82457, 77895, 68381, 68203, 68250, 68705, 70787, 72102),
  "65_79" = c(101503, 101987, 96628, 91884, 75706, 81375, 85796, 87334, 87082, 89507),
  "80+" = c(68441, 68062, 65543, 64603, 54093, 59142, 66918, 70335, 74051, 79856)
)

# ED visits 2016-2025, by sex
visits_sex <- list(
  Women = list(
    "20_34" = c(55543, 51385, 41075, 37710, 30677, 29999, 30576, 30839, 32154, 32948),
    "35_49" = c(47348, 44309, 36890, 34187, 30130, 29024, 28275, 29519, 30663, 31283),
    "50_64" = c(46571, 45659, 40091, 37588, 31978, 32394, 33009, 33381, 34638, 35530),
    "65_79" = c(51022, 51525, 47926, 45386, 36566, 40334, 42056, 42786, 42484, 43749),
    "80+" = c(41035, 40621, 38596, 37693, 31199, 33957, 38165, 40203, 41902, 44847)),
  Men = list(
    "20_34" = c(48075, 44902, 37996, 35680, 28678, 28371, 27942, 27879, 28770, 27698),
    "35_49" = c(43847, 40830, 35547, 33334, 29423, 28590, 28239, 28573, 29548, 29176),
    "50_64" = c(47958, 47064, 42366, 40307, 36403, 35809, 35241, 35324, 36149, 36572),
    "65_79" = c(50481, 50462, 48702, 46498, 39140, 41041, 43740, 44548, 44598, 45758),
    "80+" = c(27406, 27441, 26947, 26910, 22894, 25185, 28753, 30132, 32149, 35009))
)

# Population 2016-2035 by age group (both sexes)
popsize <- list(
  "20_34" = c(487081, 493575, 499333, 503185, 500757, 500504, 502883, 498479, 495082, 489286,
      485176, 482188, 480900, 480490, 483080, 486128, 490257, 494480, 497924, 501572),
  "35_49" = c(489331, 494784, 500543, 508109, 511749, 515730, 521073, 526002, 530946, 537684,
      544491, 551467, 557369, 561432, 561775, 561961, 560774, 560079, 559674, 558012),
  "50_64" = c(391981, 400531, 408193, 415186, 421865, 429628, 438112, 446261, 455272, 461393,
      464729, 467315, 468780, 469024, 471163, 471931, 473674, 475942, 479384, 482378),
  "65_79" = c(272044, 277485, 281978, 286127, 289572, 293328, 295946, 297301, 298422, 299715,
      299416, 302321, 306879, 314480, 322084, 330313, 337448, 343799, 349461, 355674),
  "80+" = c(86644, 88105, 90276, 93248, 94260, 98469, 104116, 111123, 119665, 127752,
      132468, 138650, 143910, 148083, 151584, 154082, 156719, 159053, 161088, 163346)
)

# Population 2016-2035 by age group and sex
popsize_sex <- list(
  Women = list(
    "20_34" = c(241392, 244261, 246837, 247950, 246447, 246172, 247055, 245061, 244212, 241651,
        238243, 236639, 235882, 235736, 237178, 238497, 240649, 242994, 245586, 247646),
    "35_49" = c(240716, 242834, 245120, 248359, 249936, 251458, 253775, 256183, 259448, 263433,
        265310, 268800, 271737, 273712, 273835, 274146, 273726, 273105, 272133, 271019),
    "50_64" = c(194778, 198896, 202829, 206342, 209708, 213716, 217559, 221584, 226265, 229313,
        230732, 231921, 232718, 232867, 233739, 234012, 234626, 235506, 237060, 238349),
    "65_79" = c(143571, 146137, 148339, 150381, 152386, 154031, 155112, 155590, 155923, 156357,
        155424, 156463, 158256, 161649, 165321, 169164, 172605, 175871, 178718, 181817),
    "80+" = c(54314, 54823, 55720, 57052, 57201, 59377, 62250, 65801, 70157, 74402,
        77150, 80606, 83629, 86017, 87886, 89372, 90743, 91929, 92906, 94009)),
  Men = list(
    "20_34" = c(245689, 249314, 252496, 255235, 254310, 254332, 255828, 253418, 250870, 247638,
        246933, 245550, 245017, 244754, 245902, 247632, 249608, 251486, 252339, 253926),
    "35_49" = c(248615, 251950, 255423, 259750, 261813, 264272, 267298, 269819, 271498, 274250,
        279181, 282667, 285632, 287720, 287940, 287816, 287048, 286974, 287540, 286993),
    "50_64" = c(197203, 201635, 205364, 208844, 212157, 215912, 220553, 224677, 229007, 232076,
        233998, 235393, 236062, 236157, 237423, 237918, 239048, 240436, 242323, 244029),
    "65_79" = c(128473, 131348, 133639, 135746, 137186, 139297, 140834, 141711, 142499, 143349,
        143992, 145858, 148623, 152831, 156763, 161149, 164843, 167928, 170743, 173857),
    "80+" = c(32330, 33282, 34556, 36196, 37059, 39092, 41866, 45322, 49508, 53351,
        55318, 58044, 60281, 62066, 63697, 64710, 65976, 67124, 68182, 69337))
)
```

```{r functions}
## Linear spline basis (as Stata mkspline); no knots = linear year
lin_spline <- function(x, knots) {
  if (length(knots) == 0) return(cbind(s1 = x))
  b <- c(-Inf, knots, Inf)
  out <- sapply(seq_len(length(b) - 1), function(j) {
    lo <- if (j == 1) 0 else b[j]
    if (j == 1) pmin(x, b[2]) else pmin(pmax(x - lo, 0), b[j + 1] - lo)
  })
  out <- matrix(out, ncol = length(knots) + 1)
  colnames(out) <- paste0("s", seq_len(ncol(out)))
  out
}

## Poisson model, log population offset, robust (sandwich) SEs, fitted on years <= last_obs
fit_projection <- function(v, pop, knots, last_obs = 2025, yrs = years) {
  v <- c(v, rep(NA, length(yrs) - length(v)))
  X <- cbind(1, lin_spline(yrs, knots))
  est <- yrs <= last_obs
  fit <- glm.fit(X[est, , drop = FALSE], v[est], family = poisson(),
                 offset = log(pop[est]))
  n <- sum(est)
  mu <- fit$fitted.values
  bread <- solve(crossprod(X[est, , drop = FALSE] * sqrt(mu)))
  meat <- crossprod(X[est, , drop = FALSE] * (v[est] - mu))
  V <- bread %*% meat %*% bread * n / (n - 1)
  b <- fit$coefficients
  xb <- drop(X %*% b) + log(pop)
  se <- sqrt(rowSums((X %*% V) * X))
  list(b = b, V = V, X = X, pop = pop, years = yrs,
       pred = data.frame(year = yrs, popsize = pop, visits = v,
                         pred_visits = exp(xb),
                         pred_lb = exp(xb - 1.96 * se),
                         pred_ub = exp(xb + 1.96 * se)))
}

## Projected % change: delta-method 95% CI on the log-ratio of predicted counts
pct_proj <- function(m, ref, target) {
  i <- which(m$years == ref); j <- which(m$years == target)
  dx <- m$X[j, ] - m$X[i, ]
  d <- sum(dx * m$b) + log(m$pop[j] / m$pop[i])
  s <- sqrt(drop(t(dx) %*% m$V %*% dx))
  100 * (exp(c(est = d, lb = d - 1.96 * s, ub = d + 1.96 * s)) - 1)
}

## Observed % change: 95% CI from the log-ratio of two independent Poisson counts
pct_obs <- function(n_ref, n_target) {
  d <- log(n_target / n_ref); s <- sqrt(1 / n_target + 1 / n_ref)
  100 * (exp(c(est = d, lb = d - 1.96 * s, ub = d + 1.96 * s)) - 1)
}

```

```{r fit-main}
knots_main <- c(2019, 2021)

m_main <- lapply(names(age_labels), function(k)
  fit_projection(visits[[k]], popsize[[k]], knots_main, last_obs))
names(m_main) <- names(age_labels)

pred <- do.call(rbind, lapply(names(m_main), function(k)
  cbind(agegroup = k, m_main[[k]]$pred)))
pred$agegroup <- factor(pred$agegroup, levels = names(age_labels))
pred$ed_rate <- 1000 * pred$visits / pred$popsize
pred$pred_rate <- 1000 * pred$pred_visits / pred$popsize
pred$predrate_lb <- 1000 * pred$pred_lb / pred$popsize
pred$predrate_ub <- 1000 * pred$pred_ub / pred$popsize

## By sex: offset = population of each sex within the age group
m_sex <- lapply(names(visits_sex), function(sx) {
  l <- lapply(names(age_labels), function(k)
    fit_projection(visits_sex[[sx]][[k]], popsize_sex[[sx]][[k]], knots_main, last_obs))
  names(l) <- names(age_labels); l
})
names(m_sex) <- names(visits_sex)

pred_sex <- do.call(rbind, lapply(names(m_sex), function(sx)
  do.call(rbind, lapply(names(age_labels), function(k)
    cbind(sex = sx, agegroup = k, m_sex[[sx]][[k]]$pred)))))
pred_sex$agegroup <- factor(pred_sex$agegroup, levels = names(age_labels))
pred_sex$sex <- factor(pred_sex$sex, levels = c("Women", "Men"))
```

```{r style}
pal_age <- c("20_34" = "#0099B4", "35_49" = "#42B540", "50_64" = "#925E9F",
             "65_79" = "#00468B", "80+" = "#AD002A")
pal_sex <- c(Women = "#AD002A", Men = "#00468B")

theme_pub <- function(base_size = 9) {
  theme_classic(base_size = base_size) +
    theme(axis.line = element_line(linewidth = 0.3, colour = "grey20"),
          axis.ticks = element_line(linewidth = 0.3, colour = "grey20"),
          axis.text = element_text(colour = "grey20"),
          panel.grid.major.y = element_line(linewidth = 0.2, colour = "grey90"),
          legend.position = "bottom", legend.title = element_blank(),
          legend.key.width = unit(1.4, "lines"),
          strip.background = element_blank(),
          strip.text = element_text(face = "bold", hjust = 0),
          plot.margin = margin(6, 10, 6, 6))
}
proj_shade <- annotate("rect", xmin = last_obs, xmax = Inf, ymin = -Inf, ymax = Inf,
                       fill = "grey96")
proj_line <- geom_vline(xintercept = last_obs, linetype = "dotted",
                         linewidth = 0.4, colour = "grey40")
proj_label <- function(y) annotate("text", x = last_obs + 0.3, y = y, label = "Projection",
                                   hjust = 0, vjust = 1, size = 2.6, colour = "grey40",
                                   fontface = "italic")
x_scale <- scale_x_continuous(breaks = seq(2016, 2034, 2),
                                 expand = expansion(mult = c(0.01, 0.02)))
x_scale_facet <- scale_x_continuous(breaks = c(2016, 2020, 2025, 2030, 2035))
y_comma <- function(...) scale_y_continuous(
  labels = function(x) format(x, big.mark = ",", scientific = FALSE), ...)
```

# Main analysis (both sexes)

```{r tables}
mns <- function(x) gsub("-", "−", x)
f1 <- function(x) mns(sprintf("%.1f", x))
ci1 <- function(e, l, u) mns(sprintf("%.1f (%.1f, %.1f)", e, l, u))
pc <- function(x) mns(sprintf("%s%.1f%% (%.1f, %.1f)",
                               ifelse(round(x[1], 1) >= 0, "+", ""), x[1], x[2], x[3]))
n0 <- function(x) formatC(round(x), format = "d", big.mark = ",")
lab <- sub(" years", "", age_labels)

g <- function(k, y, v) pred[pred$agegroup == k & pred$year == y, v]
gs <- function(sx, k, y, v)
  pred_sex[pred_sex$sex == sx & pred_sex$agegroup == k & pred_sex$year == y, v]
yrs_obs <- years[years <= last_obs]

T <- list(); CAP <- list(); HDR <- list(); GRP <- list()

T$t1 <- do.call(rbind, lapply(names(age_labels), function(k) data.frame(
  a = lab[[k]], o1 = f1(g(k, 2016, "ed_rate")), o2 = f1(g(k, ref_obs, "ed_rate")),
  o3 = f1(g(k, last_obs, "ed_rate")),
  p1 = ci1(g(k, 2030, "pred_rate"), g(k, 2030, "predrate_lb"), g(k, 2030, "predrate_ub")),
  p2 = ci1(g(k, 2035, "pred_rate"), g(k, 2035, "predrate_lb"), g(k, 2035, "predrate_ub")))))
names(T$t1) <- c("Age group", "2016", ref_obs, last_obs, "2030", "2035")
HDR$t1 <- c(" " = 1, "Observed" = 3, "Projected (95% CI)" = 2)
CAP$t1 <- sprintf("Table 1. Observed and projected emergency department visit rates per 1,000 population by age group in Stockholm between 2016–2035. CI: Confidence Interval.")

T$t2 <- do.call(rbind, lapply(names(age_labels), function(k) data.frame(
  a = lab[[k]], n1 = n0(g(k, ref_obs, "visits")), n2 = n0(g(k, last_obs, "visits")),
  c = pc(pct_obs(g(k, ref_obs, "visits"), g(k, last_obs, "visits"))))))
names(T$t2) <- c("Age group", ref_obs, last_obs, sprintf("Change %d–%d (95%% CI)", ref_obs, last_obs))
CAP$t2 <- sprintf("Table 2. Observed emergency department visits by age group in the Stockholm region in %d and %d, with percentage change between years. CI: Confidence Interval.", ref_obs, last_obs)

T$t3 <- do.call(rbind, lapply(names(age_labels), function(k) data.frame(
  a = lab[[k]], n1 = n0(g(k, last_obs, "pred_visits")),
  n2 = n0(g(k, 2030, "pred_visits")), c1 = pc(pct_proj(m_main[[k]], last_obs, 2030)),
  n3 = n0(g(k, 2035, "pred_visits")), c2 = pc(pct_proj(m_main[[k]], last_obs, 2035)))))
names(T$t3) <- c("Age group", last_obs, "2030", sprintf("Change %d–2030 (95%% CI)", last_obs),
                 "2035", sprintf("Change %d–2035 (95%% CI)", last_obs))
CAP$t3 <- sprintf("Table 3. Projected emergency department visits by age group in the Stockholm region for %d, 2030, and 2035, with percentage changes relative to %d. CI: Confidence Interval.", last_obs, last_obs)

T$t4 <- do.call(rbind, lapply(names(age_labels), function(k)
  do.call(rbind, lapply(c("Women", "Men"), function(sx) data.frame(
    a = if (sx == "Women") lab[[k]] else "", s = sx,
    n1 = n0(gs(sx, k, ref_obs, "visits")), n2 = n0(gs(sx, k, last_obs, "visits")),
    c = pc(pct_obs(gs(sx, k, ref_obs, "visits"), gs(sx, k, last_obs, "visits"))))))))
names(T$t4) <- c("Age group", "Sex", ref_obs, last_obs, sprintf("Change %d–%d (95%% CI)", ref_obs, last_obs))
GRP$t4 <- 2
CAP$t4 <- sprintf("Table 4. Observed emergency department visits by age group and sex in the Stockholm region in %d and %d, with percentage change between years. CI: Confidence Interval.", ref_obs, last_obs)

T$t5 <- do.call(rbind, lapply(names(age_labels), function(k)
  do.call(rbind, lapply(c("Women", "Men"), function(sx) data.frame(
    a = if (sx == "Women") lab[[k]] else "", s = sx,
    n1 = n0(gs(sx, k, last_obs, "pred_visits")),
    n2 = n0(gs(sx, k, 2030, "pred_visits")), c1 = pc(pct_proj(m_sex[[sx]][[k]], last_obs, 2030)),
    n3 = n0(gs(sx, k, 2035, "pred_visits")), c2 = pc(pct_proj(m_sex[[sx]][[k]], last_obs, 2035)))))))
names(T$t5) <- c("Age group", "Sex", last_obs, "2030", sprintf("Change %d–2030 (95%% CI)", last_obs),
                 "2035", sprintf("Change %d–2035 (95%% CI)", last_obs))
GRP$t5 <- 2
CAP$t5 <- sprintf("Table 5. Projected emergency department visits by age group and sex in the Stockholm region for %d, 2030, and 2035, with percentage changes relative to %d. CI: Confidence Interval.", last_obs, last_obs)

T$s1 <- data.frame(Year = as.character(yrs_obs), sapply(names(age_labels), function(k) n0(visits[[k]])),
                   check.names = FALSE)
names(T$s1)[-1] <- lab
CAP$s1 <- sprintf("Table S1. Input data: observed emergency department visits by age group, both sexes, Stockholm, 2016–%d (Socialstyrelsen; the youngest age band in the source is 19–34).", last_obs)

T$s2 <- data.frame(Year = as.character(yrs_obs),
                   sapply(names(age_labels), function(k) n0(visits_sex$Women[[k]])),
                   sapply(names(age_labels), function(k) n0(visits_sex$Men[[k]])),
                   check.names = FALSE)
names(T$s2) <- c("Year", paste0(lab, "​"), lab) # zero-width space keeps names unique
HDR$s2 <- c(" " = 1, "Women" = 5, "Men" = 5)
CAP$s2 <- sprintf("Table S2. Input data: observed emergency department visits by age group and sex, Stockholm, 2016–%d (Socialstyrelsen).", last_obs)

T$s3 <- data.frame(Year = as.character(years), sapply(names(age_labels), function(k) n0(popsize[[k]])),
                   check.names = FALSE)
names(T$s3)[-1] <- lab
CAP$s3 <- sprintf("Table S3. Input data: population by age group, both sexes, Stockholm, 2016–2035. Values from %d onwards are projections.", last_obs + 1)

tex_cap <- function(x) gsub("%", "\\\\%", sub("^Table S?[0-9]+\\. ", "", x))
pdf_tab <- function(id) {
  x <- T[[id]]
  k <- kbl(x, format = "latex", booktabs = TRUE, caption = tex_cap(CAP[[id]]),
           align = c("l", if (!is.null(GRP[[id]])) "l", rep("c", ncol(x) - 1 - !is.null(GRP[[id]]))),
           linesep = if (!is.null(GRP[[id]])) c("", "\\addlinespace") else "",
           col.names = sub("​", "", names(x))) |>
    kable_styling(latex_options = c("hold_position", "scale_down"), font_size = 9)
  if (!is.null(HDR[[id]])) k <- add_header_above(k, HDR[[id]])
  k
}
```

```{r tab1}
pdf_tab("t1")
```

```{r tab2}
pdf_tab("t2")
```

```{r tab3}
pdf_tab("t3")
```

```{r fig1-rates, fig.cap = "ED visits per 1,000 population by age group, Stockholm, 2016--2035. Circles: observed rates. Lines: fitted (solid) and projected (dashed) rates with 95% CIs. Dotted vertical line: last observed year."}
obs <- pred[!is.na(pred$visits), ]
fit_part <- pred[pred$year <= last_obs, ]
proj_part <- pred[pred$year >= last_obs, ]

ggplot(pred, aes(year, colour = agegroup, fill = agegroup)) +
  proj_shade + proj_line +
  geom_ribbon(aes(ymin = predrate_lb, ymax = predrate_ub), alpha = 0.18, colour = NA) +
  geom_line(data = fit_part, aes(y = pred_rate), linewidth = 0.7) +
  geom_line(data = proj_part, aes(y = pred_rate), linewidth = 0.7, linetype = "22") +
  geom_point(data = obs, aes(y = ed_rate), size = 1.4, shape = 21, fill = "white", stroke = 0.7) +
  scale_colour_manual(values = pal_age, labels = age_labels) +
  scale_fill_manual(values = pal_age, labels = age_labels) +
  x_scale +
  scale_y_continuous(limits = c(0, NA), breaks = seq(0, 1200, 100),
                     expand = expansion(mult = c(0, 0.03))) +
  proj_label(max(pred$predrate_ub)) +
  labs(x = "Year", y = "ED visits per 1,000 population") +
  guides(colour = guide_legend(nrow = 1), fill = guide_legend(nrow = 1)) +
  theme_pub()
```

```{r fig2-counts, fig.cap = "Number of ED visits by age group, Stockholm, 2016--2035. Circles: observed counts. Lines: fitted (solid) and projected (dashed) counts with 95% CIs."}
ggplot(pred, aes(year, colour = agegroup, fill = agegroup)) +
  proj_shade + proj_line +
  geom_ribbon(aes(ymin = pred_lb, ymax = pred_ub), alpha = 0.18, colour = NA) +
  geom_line(data = fit_part, aes(y = pred_visits), linewidth = 0.7) +
  geom_line(data = proj_part, aes(y = pred_visits), linewidth = 0.7, linetype = "22") +
  geom_point(data = obs, aes(y = visits), size = 1.4, shape = 21, fill = "white", stroke = 0.7) +
  scale_colour_manual(values = pal_age, labels = age_labels) +
  scale_fill_manual(values = pal_age, labels = age_labels) +
  x_scale + y_comma(limits = c(0, NA), expand = expansion(mult = c(0, 0.03))) +
  proj_label(max(pred$pred_ub)) +
  labs(x = "Year", y = "Number of ED visits") +
  guides(colour = guide_legend(nrow = 1), fill = guide_legend(nrow = 1)) +
  theme_pub()
```

```{r fig3-counts-by-agegroup, fig.height = 4.72, fig.cap = "Number of ED visits by age group, one panel per age group (own y-axis scale). Dots: observed counts. Lines: fitted (solid) and projected (dashed) counts with 95% CIs."}
ggplot(pred, aes(year, colour = agegroup, fill = agegroup)) +
  proj_shade + proj_line +
  geom_ribbon(aes(ymin = pred_lb, ymax = pred_ub), alpha = 0.22, colour = NA) +
  geom_line(data = fit_part, aes(y = pred_visits), linewidth = 0.7) +
  geom_line(data = proj_part, aes(y = pred_visits), linewidth = 0.7, linetype = "22") +
  geom_point(data = obs, aes(y = visits), size = 1.3, colour = "grey15") +
  facet_wrap(~ agegroup, ncol = 3, scales = "free_y", labeller = as_labeller(age_labels)) +
  scale_colour_manual(values = pal_age) + scale_fill_manual(values = pal_age) +
  x_scale_facet + y_comma() +
  labs(x = "Year", y = "Number of ED visits") +
  theme_pub() + theme(legend.position = "none", panel.spacing = unit(1, "lines"))
```

# Sex-specific analysis

Sex-specific models use the population of each sex within each age group as the offset.

```{r tab4}
pdf_tab("t4")
```

```{r tab5}
pdf_tab("t5")
```

```{r fig4-counts-by-sex, fig.height = 4.72, fig.cap = "Number of ED visits by sex and age group, one panel per age group (own y-axis scale). Circles: observed counts. Lines: fitted (solid) and projected (dashed) counts with 95% CIs."}
obs_s <- pred_sex[!is.na(pred_sex$visits), ]
fit_s <- pred_sex[pred_sex$year <= last_obs, ]
proj_s <- pred_sex[pred_sex$year >= last_obs, ]

ggplot(pred_sex, aes(year, colour = sex, fill = sex)) +
  proj_shade + proj_line +
  geom_ribbon(aes(ymin = pred_lb, ymax = pred_ub), alpha = 0.18, colour = NA) +
  geom_line(data = fit_s, aes(y = pred_visits), linewidth = 0.7) +
  geom_line(data = proj_s, aes(y = pred_visits), linewidth = 0.7, linetype = "22") +
  geom_point(data = obs_s, aes(y = visits), size = 1.2, shape = 21, fill = "white", stroke = 0.6) +
  facet_wrap(~ agegroup, ncol = 3, scales = "free_y", labeller = as_labeller(age_labels)) +
  scale_colour_manual(values = pal_sex) + scale_fill_manual(values = pal_sex) +
  x_scale_facet + y_comma() +
  labs(x = "Year", y = "Number of ED visits") +
  theme_pub() +
  theme(legend.position = c(0.84, 0.25), legend.direction = "vertical",
        legend.text = element_text(size = 9), panel.spacing = unit(1, "lines"))
```

# Sensitivity analysis: knot specification

```{r fit-sens}
specs <- list("No knots" = numeric(0),
              "Knot: 2020" = 2020,
              "Knots: 2020 and 2022" = c(2020, 2022),
              "Knots: 2019 and 2021 (main analysis)" = c(2019, 2021))
pal_spec <- setNames(c("#ED0000", "#FDAF00", "#42B540", "#00468B"), names(specs))
lty_spec <- setNames(c("solid", "42", "22", "solid"), names(specs))
lwd_spec <- setNames(c(0.6, 0.6, 0.6, 0.9), names(specs))

sens <- do.call(rbind, lapply(names(specs), function(sp)
  do.call(rbind, lapply(names(age_labels), function(k) {
    m <- fit_projection(visits[[k]], popsize[[k]], specs[[sp]], last_obs)$pred
    cbind(spec = sp, agegroup = k, m)
  }))))
sens$spec <- factor(sens$spec, levels = names(specs))
sens$agegroup <- factor(sens$agegroup, levels = names(age_labels))
sens$pred_rate <- 1000 * sens$pred_visits / sens$popsize
sens$ed_rate <- 1000 * sens$visits / sens$popsize

sens_sex <- do.call(rbind, lapply(names(specs), function(sp)
  do.call(rbind, lapply(names(visits_sex), function(sx)
    do.call(rbind, lapply(names(age_labels), function(k) {
      m <- fit_projection(visits_sex[[sx]][[k]], popsize_sex[[sx]][[k]], specs[[sp]], last_obs)$pred
      cbind(spec = sp, sex = sx, agegroup = k, m)
    }))))))
sens_sex$spec <- factor(sens_sex$spec, levels = names(specs))
sens_sex$agegroup <- factor(sens_sex$agegroup, levels = names(age_labels))

sens_plot <- function(d, y, yobs, ylab) {
  ggplot(d, aes(year)) +
    proj_line +
    geom_line(aes(y = .data[[y]], colour = spec, linetype = spec, linewidth = spec)) +
    geom_point(data = d[d$spec == names(specs)[1] & !is.na(d$visits), ],
               aes(y = .data[[yobs]]), size = 1.1, colour = "black") +
    facet_wrap(~ agegroup, ncol = 3, scales = "free_y", labeller = as_labeller(age_labels)) +
    scale_colour_manual(values = pal_spec) +
    scale_linetype_manual(values = lty_spec) +
    scale_linewidth_manual(values = lwd_spec) +
    x_scale_facet + y_comma() +
    labs(x = "Year", y = ylab) +
    theme_pub() +
    theme(legend.position = c(0.84, 0.25), legend.direction = "vertical",
          legend.key.width = unit(2, "lines"), panel.spacing = unit(1, "lines"))
}
```

```{r fig5-sens-rates, fig.height = 4.72, fig.cap = "Sensitivity analysis: projected ED visits per 1,000 population by age group under four knot specifications. Dots: observed rates. Dotted vertical line: last observed year."}
sens_plot(sens, "pred_rate", "ed_rate", "ED visits per 1,000 population")
```

```{r fig6-sens-women, fig.height = 4.72, fig.cap = "Sensitivity analysis, women: projected number of ED visits by age group under four knot specifications. Dots: observed counts. Dotted vertical line: last observed year."}
sens_plot(sens_sex[sens_sex$sex == "Women", ], "pred_visits", "visits", "Number of ED visits")
```

```{r fig7-sens-men, fig.height = 4.72, fig.cap = "Sensitivity analysis, men: projected number of ED visits by age group under four knot specifications. Dots: observed counts. Dotted vertical line: last observed year."}
sens_plot(sens_sex[sens_sex$sex == "Men", ], "pred_visits", "visits", "Number of ED visits")
```
