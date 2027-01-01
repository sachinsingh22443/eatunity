-- AlterTable
ALTER TABLE `dish` ADD COLUMN `allergens` VARCHAR(191) NULL,
    ADD COLUMN `calories` INTEGER NULL,
    ADD COLUMN `carbs` INTEGER NULL,
    ADD COLUMN `description` TEXT NULL,
    ADD COLUMN `fats` INTEGER NULL,
    ADD COLUMN `protein` INTEGER NULL;
