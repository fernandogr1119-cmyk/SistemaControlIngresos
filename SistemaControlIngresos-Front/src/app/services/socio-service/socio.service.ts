import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class SocioService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/Socio';

  getAllSocios(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllSocios`);
  }

  getSocioById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetSocioById?id=${id}`);
  }

  insertSocioAsync(socio: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertSocio`, socio);
  }

  updateSocioAsync(socio: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateSocio`, socio);
  }

  toggleSocioStatus(id: number): Observable<any> {
    return this.http.put(`${this.baseUrl}/ToggleSocioStatus?id=${id}`, {});
  }
}