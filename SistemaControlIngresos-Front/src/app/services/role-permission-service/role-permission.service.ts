import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class RolePermissionService {
  constructor(private http: HttpClient) { }
  private baseUrl = environment.url + '/RolePermission';

  getRoles(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetRoles`);
  }

  getModules(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetModules`);
  }

  getRolePermissions(roleName: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetRolePermissions?roleName=${encodeURIComponent(roleName)}`);
  }

  saveRolePermissions(permissions: any[]): Observable<any> {
    return this.http.post(`${this.baseUrl}/SaveRolePermissions`, permissions);
  }
}
