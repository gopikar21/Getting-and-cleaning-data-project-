library(dplyr)

if(!file.exists("UCI HAR Dataset")) {
  download.file("https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip", "data.zip")
  unzip("data.zip")
}

x_train <- read.table("UCI HAR Dataset/train/X_train.txt")
y_train <- read.table("UCI HAR Dataset/train/y_train.txt")
subject_train <- read.table("UCI HAR Dataset/train/subject_train.txt")
x_test <- read.table("UCI HAR Dataset/test/X_test.txt")
y_test <- read.table("UCI HAR Dataset/test/y_test.txt")
subject_test <- read.table("UCI HAR Dataset/test/subject_test.txt")
features <- read.table("UCI HAR Dataset/features.txt")
activity_labels <- read.table("UCI HAR Dataset/activity_labels.txt", col.names = c("code", "activity"))

X <- rbind(x_train, x_test)
Y <- rbind(y_train, y_test)
Subject <- rbind(subject_train, subject_test)
colnames(X) <- features[,2]
colnames(Y) <- "code"
colnames(Subject) <- "subject"
merged <- cbind(Subject, Y, X)

tidy <- merged %>% select(subject, code, contains("mean"), contains("std"))
tidy$code <- activity_labels[tidy$code, 2]

names(tidy)[2] <- "activity"
names(tidy) <- gsub("Acc", "Accelerometer", names(tidy))
names(tidy) <- gsub("Gyro", "Gyroscope", names(tidy))
names(tidy) <- gsub("BodyBody", "Body", names(tidy))
names(tidy) <- gsub("Mag", "Magnitude", names(tidy))
names(tidy) <- gsub("^t", "Time", names(tidy))
names(tidy) <- gsub("^f", "Frequency", names(tidy))
names(tidy) <- gsub("tBody", "TimeBody", names(tidy))
names(tidy) <- gsub("-mean\\(\\)", "Mean", names(tidy), ignore.case = TRUE)
names(tidy) <- gsub("-std\\(\\)", "STD", names(tidy), ignore.case = TRUE)
names(tidy) <- gsub("-freq\\(\\)", "Frequency", names(tidy), ignore.case = TRUE)
names(tidy) <- gsub("angle", "Angle", names(tidy))
names(tidy) <- gsub("gravity", "Gravity", names(tidy))

final_tidy <- tidy %>% group_by(subject, activity) %>%
  summarise_all(mean)
write.table(final_tidy, "tidy_data.txt", row.names = FALSE)