df <- data.frame(
  age = c(10, 11, 13, 15, 22, 34, 80),
  sex = c("M", "F", "M", "F", "M", "F", "M")
)

schema <- list(
  check_duplicates = FALSE,
  check_completeness = FALSE,
  columns = list(
    age = list(type = "integer", optional = FALSE),
    sex = list(type = "character", optional = FALSE)
  )
)

validator <- new_validator(df, schema)

test_that("custom checks work with standard evaluation", {
  condition <- df$age > 20

  expect_no_error(
    validator <- add_check(
      validator,
      description = "Age greater than 20",
      condition = condition
    )
  )
})

test_that("custom checks are labelled correctly", {
  condition <- df$age > 20

  validator <- add_check(
    validator,
    description = "Age is greater than 20",
    condition = condition
  ) 
  validator <- validator |> check()
  
  log <- validator$log

  expect_equal(log[[2]]$description, "Age is greater than 20")

})

test_that("custom checks work within validator$data environment", {
  expect_no_error(
    add_check(
      validator,
      description = "Age is greater than 20",
      condition = age > 20
    )
  )

  validator <- validator |> add_check("Age greater than 20", condition = age > 20) 
  validator <- validator |> check()

  expect_equal(validator$log[[2]]$outcome, "fail")
  expect_equal(validator$log[[2]]$failing_ids, c(1, 2, 3, 4))
  expect_equal(validator$log[[2]]$n_failing, 4)
})

test_that("add check does not execute and add and evaluate runs both checks", {
  validator <- new_validator(df, schema)

  # Add check without evaluating
  validator <- add_check(validator, "Age greater than 20", condition = age > 20)
  # only containing system info
  expect_equal(length(validator$log), 1)

  # Add check and evaluate immediately
  validator <- add_check_and_evaluate(validator, "Age less than 20", condition = age < 20)
  expect_equal(validator$log[[2]]$description, "Age greater than 20")
  expect_equal(validator$log[[2]]$outcome, "fail")
  expect_equal(validator$log[[3]]$description, "Age less than 20")
  expect_equal(validator$log[[3]]$outcome, "fail")
})