-- CreateTable
CREATE TABLE `PaymentOrder` (
    `id` VARCHAR(191) NOT NULL,
    `userId` VARCHAR(191) NOT NULL,
    `input` JSON NOT NULL,
    `total` INTEGER NOT NULL,
    `walletPaise` INTEGER NOT NULL,
    `onlinePaise` INTEGER NOT NULL,
    `status` VARCHAR(191) NOT NULL DEFAULT 'CREATED',
    `paymentId` VARCHAR(191) NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `PaymentOrder_paymentId_key`(`paymentId`),
    INDEX `PaymentOrder_userId_idx`(`userId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
