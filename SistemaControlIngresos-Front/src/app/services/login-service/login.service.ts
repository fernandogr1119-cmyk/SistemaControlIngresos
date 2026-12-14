import { environment } from 'src/environments/URL-API';
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';


@Injectable({
  providedIn: 'root'
})
export class LoginService {

  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/User';

  login(credentials: { email: string; password: string }): Observable<any> {
    return this.http.post(`${this.baseUrl}/Login`, credentials);
  }

  getAllUsers(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllUsers`);
  }

  verifyUserPassword(User: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/VerifyUserPassword`, User);
  }

  changePassword(data: { currentPassword: string; newPassword: string }): Observable<any> {
    return this.http.post(`${this.baseUrl}/ChangePassword`, data);
  }

  insertUserAsync(User: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertUser`, User);
  }

  updateUserAsync(User: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateUserAsync`, User);
  }

  toggleUserStatusAsync(User: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/ToggleUserStatus`, User);
  }

}
