import { UserStatus } from './user.constants.js';
export class UserMapper {
    static toUserDto(user) {
        return {
            id: user.id,
            name: user.name,
            username: user.username,
            phone: user.phone,
            email: user.email,
            gender: user.gender,
            dob: user.dob,
            isVerified: user.isVerified,
            status: user.status,
            isAdmin: user.isAdmin,
            createdAt: user.createdAt.toISOString(),
        };
    }
    static toUserMiniDto(user) {
        return {
            id: user.id,
            name: user.name,
            username: user.username,
            status: user.status || UserStatus.ACTIVE,
            isVerified: user.isVerified ?? false,
            avatarUrl: null,
        };
    }
    static toUserFullDto(fullProfile) {
        const { user, profile } = fullProfile;
        return {
            ...UserMapper.toUserDto(user),
            bio: profile?.bio ?? null,
            skills: profile?.skills ?? [],
        };
    }
}
