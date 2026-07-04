suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
})

load_walmart_data <- function(data_dir = file.path("..", "data", "raw")) {
  required_files <- c(
    "calendar.csv",
    "sales_test_validation.csv",
    "sales_train_validation.csv",
    "sell_prices.csv"
  )

  file_paths <- file.path(data_dir, required_files)
  missing_files <- required_files[!file.exists(file_paths)]

  if (length(missing_files) > 0) {
    stop(
      paste(
        "Missing required data files in", data_dir, ":",
        paste(missing_files, collapse = ", ")
      ),
      call. = FALSE
    )
  }

  list(
    calendar = read_csv(file.path(data_dir, "calendar.csv"), show_col_types = FALSE),
    sales_test_validation = read_csv(
      file.path(data_dir, "sales_test_validation.csv"),
      show_col_types = FALSE
    ),
    sales_train_validation = read_csv(
      file.path(data_dir, "sales_train_validation.csv"),
      show_col_types = FALSE
    ),
    sell_prices = read_csv(file.path(data_dir, "sell_prices.csv"), show_col_types = FALSE)
  )
}

build_state_daily_panel <- function(calendar, sales_train_validation, sales_test_validation, sell_prices) {
  combined_sales <- sales_train_validation %>%
    right_join(
      sales_test_validation,
      by = c("item_id", "dept_id", "cat_id", "store_id", "state_id"),
      suffix = c("_train", "_test"),
      na_matches = "never"
    )

  sales_day_columns <- grep("^d_", names(combined_sales), value = TRUE)
  date_sequence <- seq(as.Date("2011-01-29"), by = "1 day", length.out = length(sales_day_columns))

  combined_sales <- combined_sales %>%
    rename_with(~ as.character(date_sequence), all_of(sales_day_columns))

  state_daily_sales <- combined_sales %>%
    group_by(state_id) %>%
    summarise(across(starts_with("201"), sum, na.rm = TRUE), .groups = "drop") %>%
    pivot_longer(cols = -state_id, names_to = "date", values_to = "units") %>%
    pivot_wider(names_from = state_id, values_from = units) %>%
    mutate(date = as.Date(date))

  calendar_trimmed <- calendar[-c(1942:1969), ] %>%
    mutate(date = as.Date(date))

  daily_panel <- state_daily_sales %>%
    right_join(calendar_trimmed, by = "date", na_matches = "never")

  state_prices <- sell_prices %>%
    group_by(store_id, wm_yr_wk) %>%
    summarise(avg_price = mean(sell_price), .groups = "drop") %>%
    pivot_wider(names_from = store_id, values_from = avg_price) %>%
    mutate(
      CA_Price = (CA_1 + CA_2 + CA_3 + CA_4) / 4,
      TX_Price = (TX_1 + TX_2 + TX_3) / 3,
      WI_Price = (WI_1 + WI_2 + WI_3) / 3
    ) %>%
    select(wm_yr_wk, CA_Price, TX_Price, WI_Price)

  state_prices_daily <- state_prices[rep(seq_len(nrow(state_prices)), each = 7), ] %>%
    slice(-(1942:1974))

  daily_panel %>%
    left_join(state_prices_daily, by = "wm_yr_wk") %>%
    distinct(date, .keep_all = TRUE)
}

prepare_model_frame <- function(daily_panel) {
  daily_panel %>%
    mutate(
      combined_month = factor(month),
      combined_day = factor(weekday),
      combined_event1 = factor(event_name_1),
      combined_event2 = factor(event_name_2),
      snap_CA = factor(snap_CA),
      snap_TX = factor(snap_TX),
      snap_WI = factor(snap_WI)
    ) %>%
    mutate(
      combined_event1 = relevel(combined_event1, ref = "NA"),
      combined_event2 = relevel(combined_event2, ref = "NA"),
      combined_day = relevel(combined_day, ref = "Sunday")
    )
}

calculate_rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted) ^ 2))
}
