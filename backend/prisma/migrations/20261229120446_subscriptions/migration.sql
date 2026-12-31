-- CreateTable
CREATE TABLE `Subscription` (
    `id` VARCHAR(191) NOT NULL,
    `userId` VARCHAR(191) NOT NULL,
    `activeKey` VARCHAR(191) NULL,
    `planCode` VARCHAR(191) NOT NULL,
    `chefId` VARCHAR(191) NOT NULL,
    `days` INTEGER NOT NULL,
    `total` INTEGER NOT NULL,
    `startDate` DATE NOT NULL,
    `endDate` DATE NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `Subscription_activeKey_key`(`activeKey`),
    INDEX `Subscription_userId_idx`(`userId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `ScheduledMeal` (
    `id` VARCHAR(191) NOT NULL,
    `subscriptionId` VARCHAR(191) NOT NULL,
    `date` DATE NOT NULL,
    `slot` VARCHAR(191) NOT NULL,
    `isOn` BOOLEAN NOT NULL DEFAULT true,
    `pricePaise` INTEGER NOT NULL,

    UNIQUE INDEX `ScheduledMeal_subscriptionId_date_slot_key`(`subscriptionId`, `date`, `slot`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `ScheduledMeal` ADD CONSTRAINT `ScheduledMeal_subscriptionId_fkey` FOREIGN KEY (`subscriptionId`) REFERENCES `Subscription`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
