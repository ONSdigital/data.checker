skip_if_no_spark_package <- function() {
  tryCatch(
    find.package("sparklyr"),
    error = function(e){
      skip("spaklyr package not found")
    }
  )
}



test_that("sparklyr type checks", {
  skip_if_no_spark_package()
df = data.frame(a = 1:10, b = 0:9)

schema = list(check_duplicates = FALSE,
              check_completeness= FALSE,
              columns= list(
                a = list(type= "double",
                         min_val= 1,
                         allow_na= FALSE,
                         optional= FALSE
                ),
                b = list(type= "integer",
                         min_val= 1,
                         allow_na= FALSE,
                         optional= FALSE
                )
              )
)

sparklyr::spark_home_set("C:\\spark")

sparklyr::spark_get_java("C:\\Program Files\\Java\\jdk1.8.0_201")

sc <- sparklyr::spark_connect(master = "local")



df = data.frame(a = 1:10, b = 0:9)
sdf <- sparklyr::copy_to(sc, df, overwrite = TRUE)
spark_validator = data.checker::new_validator(sdf,schema)
spark_validator = check_types(spark_validator)

expect_equal(spark_validator$log[[2]]$outcome, "fail")
expect_equal(spark_validator$log[[2]]$n_failing, 1)
})
