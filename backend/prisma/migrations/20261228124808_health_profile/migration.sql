-- CreateTable
CREATE TABLE `HealthProfile` (
    `userId` VARCHAR(191) NOT NULL,
    `fullName` VARCHAR(191) NOT NULL,
    `age` INTEGER NOT NULL,
    `gender` VARCHAR(191) NOT NULL,
    `heightCm` INTEGER NOT NULL,
    `weightKg` INTEGER NOT NULL,
    `goal` VARCHAR(191) NOT NULL,
    `food` VARCHAR(191) NOT NULL,
    `address` TEXT NOT NULL,
    `updatedAt` DATETIME(3) NOT NULL,

    PRIMARY KEY (`userId`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
