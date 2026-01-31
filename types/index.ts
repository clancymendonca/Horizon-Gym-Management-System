export interface Member {
  memberId: number
  memberImage?: string
  memberName: string
  joinDate: string
  membershipPackage: string
  memberPhone?: string
  memberEmail?: string
  memberAge?: number
  memberAddress?: string
  memberGender?: string
  packageExpiry: string
  dateOfBirth?: string
  created_at?: string
  updated_at?: string
}

export interface Package {
  packageid: number
  package_name: string
  package_price: number
  package_duration: string
  created_at?: string
  updated_at?: string
}

export interface AdminUser {
  id: string
  username: string
  password_hash: string
  created_at?: string
  updated_at?: string
}

export interface LoginCredentials {
  username: string
  password: string
}

export interface RenewalData {
  memberId: number
  memberName: string
  renewaldate: string
  membershipPackage: string
}
