-- CreateTable
CREATE TABLE `MenuEntry` (
    `id` VARCHAR(191) NOT NULL,
    `chefId` VARCHAR(191) NOT NULL,
    `dishId` VARCHAR(191) NOT NULL,
    `date` DATE NOT NULL,
    `slot` VARCHAR(191) NOT NULL,

    UNIQUE INDEX `MenuEntry_chefId_date_slot_dishId_key`(`chefId`, `date`, `slot`, `dishId`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
