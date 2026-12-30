import { pgTable, uuid, varchar, numeric, integer, boolean, timestamp, text, jsonb, index, pgEnum, } from 'drizzle-orm/pg-core';
import { users } from './core.schema.js';
export const orderStatusEnum = pgEnum('order_status', [
    'PENDING',
    'PAID',
    'PROCESSING',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED',
    'REFUNDED',
]);
export const categories = pgTable('commerce_categories', {
    id: uuid('id').primaryKey().defaultRandom(),
    name: varchar('name', { length: 100 }).notNull(),
    slug: varchar('slug', { length: 100 }).notNull().unique(),
    parentId: uuid('parent_id'),
    description: text('description'),
    icon: varchar('icon', { length: 255 }),
    isActive: boolean('is_active').default(true).notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).defaultNow().notNull(),
});
export const products = pgTable('commerce_products', {
    id: uuid('id').primaryKey().defaultRandom(),
    title: varchar('title', { length: 255 }).notNull(),
    slug: varchar('slug', { length: 255 }).notNull().unique(),
    description: text('description'),
    categoryId: uuid('category_id').references(() => categories.id, { onDelete: 'set null' }),
    price: numeric('price', { precision: 10, scale: 2 }).notNull(),
    salePrice: numeric('sale_price', { precision: 10, scale: 2 }),
    sku: varchar('sku', { length: 100 }).unique(),
    stockQuantity: integer('stock_quantity').default(0).notNull(),
    isActive: boolean('is_active').default(true).notNull(),
    images: text('images').array().default([]),
    attributes: jsonb('attributes').default({}),
    createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).defaultNow().notNull(),
}, (table) => [
    index('idx_products_category').on(table.categoryId),
    index('idx_products_active').on(table.isActive),
]);
export const carts = pgTable('commerce_carts', {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
        .notNull()
        .unique()
        .references(() => users.id, { onDelete: 'cascade' }),
    items: jsonb('items').default([]).notNull(), // Array of { productId, quantity, price }
    totalAmount: numeric('total_amount', { precision: 10, scale: 2 }).default('0.00').notNull(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).defaultNow().notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
});
export const orders = pgTable('commerce_orders', {
    id: uuid('id').primaryKey().defaultRandom(),
    orderNumber: varchar('order_number', { length: 50 }).notNull().unique(),
    userId: uuid('user_id')
        .notNull()
        .references(() => users.id, { onDelete: 'cascade' }),
    status: orderStatusEnum('status').default('PENDING').notNull(),
    totalAmount: numeric('total_amount', { precision: 10, scale: 2 }).notNull(),
    discountAmount: numeric('discount_amount', { precision: 10, scale: 2 }).default('0.00'),
    taxAmount: numeric('tax_amount', { precision: 10, scale: 2 }).default('0.00'),
    shippingAmount: numeric('shipping_amount', { precision: 10, scale: 2 }).default('0.00'),
    items: jsonb('items').notNull(),
    shippingAddress: jsonb('shipping_address').notNull(),
    paymentDetails: jsonb('payment_details').default({}),
    createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).defaultNow().notNull(),
}, (table) => [
    index('idx_orders_user').on(table.userId),
    index('idx_orders_status').on(table.status),
]);
