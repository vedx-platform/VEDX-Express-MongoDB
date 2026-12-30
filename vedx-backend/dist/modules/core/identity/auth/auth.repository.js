import { UserRepository } from '../user/index.js';
export class AuthRepository {
    static async findUserById(id) {
        return UserRepository.findById(id);
    }
    static async findUserByIdentifier(identifier) {
        return UserRepository.findByIdentifier(identifier);
    }
    static async findUserByPhone(phone) {
        return UserRepository.findByPhone(phone);
    }
    static async findUserByEmail(email) {
        return UserRepository.findByEmail(email);
    }
    static async findUserByUsername(username) {
        return UserRepository.findByUsername(username);
    }
    static async findUserByAadhaarHash(aadhaarHash) {
        return UserRepository.findByAadhaarHash(aadhaarHash);
    }
    static async createUser(userData) {
        return UserRepository.createWithProfile(userData);
    }
    static async updateUser(id, updateData) {
        return UserRepository.update(id, updateData);
    }
    static async updatePassword(id, passwordHash) {
        return UserRepository.update(id, { passwordHash });
    }
}
