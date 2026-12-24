striped_rows <- function(table) {
  styles <- table[["_styles"]]
  fills <- vapply(styles$styles, function(style) identical(style$cell_fill$color, "#F2F2F2"), logical(1))
  sort(unique(styles$rownum[fills]))
}

test_that("every second row is striped", {
  expect_equal(striped_rows(tcdsb_gt_table(head(mtcars, 5))), c(2, 4))
})

test_that("a table with one row or none has no stripes and is not an error", {
  expect_length(striped_rows(tcdsb_gt_table(head(mtcars, 1))), 0)
  expect_no_error(gt::as_raw_html(tcdsb_gt_table(head(mtcars, 1))))
  expect_no_error(gt::as_raw_html(tcdsb_gt_table(head(mtcars, 0))))
})
