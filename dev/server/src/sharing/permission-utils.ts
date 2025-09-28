import { AccessLevel } from '../schemas/file-permission.schema';

export class PermissionUtils {
  /**
   * Get all permissions implied by a given access level
   * E.g., EDIT implies VIEW, SHARE requires EDIT, DOWNLOAD is independent
   */
  static getImpliedPermissions(accessLevel: AccessLevel): AccessLevel[] {
    switch (accessLevel) {
      case AccessLevel.OWNER:
        return [AccessLevel.OWNER, AccessLevel.SHARE, AccessLevel.EDIT, AccessLevel.VIEW, AccessLevel.DOWNLOAD];
      
      case AccessLevel.SHARE:
        // SHARE is only granted if user has EDIT access
        return [AccessLevel.SHARE, AccessLevel.EDIT, AccessLevel.VIEW];
      
      case AccessLevel.EDIT:
        // EDIT includes VIEW but not necessarily DOWNLOAD or SHARE
        return [AccessLevel.EDIT, AccessLevel.VIEW];
      
      case AccessLevel.DOWNLOAD:
        // DOWNLOAD is independent but should include basic viewing
        return [AccessLevel.DOWNLOAD];
      
      case AccessLevel.VIEW:
        return [AccessLevel.VIEW];
      
      default:
        return [];
    }
  }

  /**
   * Check if a user's access level satisfies the required permission
   */
  static hasPermission(userAccessLevel: AccessLevel, requiredPermission: AccessLevel): boolean {
    const impliedPermissions = this.getImpliedPermissions(userAccessLevel);
    return impliedPermissions.includes(requiredPermission);
  }

  /**
   * Check if multiple user permissions satisfy any of the required permissions
   */
  static hasAnyPermission(userPermissions: AccessLevel[], requiredPermissions: AccessLevel[]): boolean {
    for (const userPermission of userPermissions) {
      const impliedPermissions = this.getImpliedPermissions(userPermission);
      for (const requiredPermission of requiredPermissions) {
        if (impliedPermissions.includes(requiredPermission)) {
          return true;
        }
      }
    }
    return false;
  }

  /**
   * Validate permission combination rules
   * - SHARE can only be granted if user has EDIT access
   * - DOWNLOAD requires VIEW or EDIT access
   */
  static validatePermissionCombination(permissions: AccessLevel[]): boolean {
    const hasEdit = permissions.includes(AccessLevel.EDIT) || permissions.includes(AccessLevel.OWNER);
    const hasView = permissions.includes(AccessLevel.VIEW) || hasEdit;
    const hasShare = permissions.includes(AccessLevel.SHARE);
    const hasDownload = permissions.includes(AccessLevel.DOWNLOAD);

    // SHARE requires EDIT access
    if (hasShare && !hasEdit) {
      return false;
    }

    // DOWNLOAD requires VIEW or EDIT access  
    if (hasDownload && !hasView) {
      return false;
    }

    return true;
  }

  /**
   * Get the highest permission level from a list
   */
  static getHighestPermission(permissions: AccessLevel[]): AccessLevel | null {
    const hierarchy = [AccessLevel.VIEW, AccessLevel.DOWNLOAD, AccessLevel.EDIT, AccessLevel.SHARE, AccessLevel.OWNER];
    
    for (let i = hierarchy.length - 1; i >= 0; i--) {
      if (permissions.includes(hierarchy[i])) {
        return hierarchy[i];
      }
    }
    
    return null;
  }

  /**
   * Check if a permission is valid for public files
   * Public files should only allow VIEW and DOWNLOAD permissions
   */
  static isValidPublicPermission(permission: AccessLevel): boolean {
    return [AccessLevel.VIEW, AccessLevel.DOWNLOAD].includes(permission);
  }
}