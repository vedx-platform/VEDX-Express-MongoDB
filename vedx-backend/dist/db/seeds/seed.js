import { initializeDatabase, closeDatabase, getDb } from '../../bootstrap/database.bootstrap.js';
import { users, userProfiles, organizations, campuses } from '../schema/index.js';
import bcrypt from 'bcrypt';
import { logger } from '../../shared/observability/index.js';
import { UserStatus, Gender } from '../../modules/core/identity/user/user.enums.js';
import { OrganizationStatus, OrganizationType, } from '../../modules/core/tenant/organization/organization.enums.js';
import { CampusStatus } from '../../modules/core/tenant/campus/campus.enums.js';
async function runSeed() {
    logger.info('🌱 Seeding development PostgreSQL database...');
    await initializeDatabase();
    const db = getDb();
    const passwordHash = await bcrypt.hash('Admin@123456', 10);
    // Insert super admin user
    const [adminUser] = await db
        .insert(users)
        .values({
        name: 'Super Admin',
        username: 'superadmin',
        aadhaarHash: 'seed_super_admin_aadhaar_hash',
        email: 'admin@vedx.com',
        phone: '+919999999999',
        passwordHash,
        gender: Gender.MALE,
        dob: '1990-01-01',
        isAdmin: true,
        isVerified: true,
        status: UserStatus.ACTIVE,
    })
        .onConflictDoNothing()
        .returning();
    if (adminUser) {
        await db.insert(userProfiles).values({
            userId: adminUser.id,
            bio: 'Initial system super admin account',
        });
        logger.info(`✅ Created Super Admin user (id: ${adminUser.id})`);
        // Create demo organization
        const [demoOrg] = await db
            .insert(organizations)
            .values({
            name: 'VEDX University',
            code: 'VEDX_UNIV',
            type: OrganizationType.UNIVERSITY,
            status: OrganizationStatus.ACTIVE,
            verified: true,
            createdBy: adminUser.id,
        })
            .onConflictDoNothing()
            .returning();
        if (demoOrg) {
            logger.info(`✅ Created Demo Organization (id: ${demoOrg.id})`);
            // Create demo campus
            const [demoCampus] = await db
                .insert(campuses)
                .values({
                organizationId: demoOrg.id,
                name: 'Main Campus',
                code: 'MAIN',
                status: CampusStatus.ACTIVE,
                isMainCampus: true,
                createdBy: adminUser.id,
            })
                .onConflictDoNothing()
                .returning();
            if (demoCampus) {
                logger.info(`✅ Created Main Campus (id: ${demoCampus.id})`);
            }
        }
    }
    else {
        logger.info('ℹ️ Super Admin user already exists.');
    }
    logger.info('✅ Database seeding complete');
    await closeDatabase();
}
runSeed().catch((err) => {
    logger.error('❌ Seeding failed:', err);
    process.exit(1);
});
