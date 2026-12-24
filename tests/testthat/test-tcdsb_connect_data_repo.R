test_that("tcdsb_connect_data_repo() is defunct and points to DBI::dbConnect()", {
  expect_error(tcdsb_connect_data_repo(), class = "defunctError")
  expect_error(tcdsb_connect_data_repo(), "DBI::dbConnect\\(\\) directly")
})
