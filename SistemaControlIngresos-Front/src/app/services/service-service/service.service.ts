import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class ServiceService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/Service';

  getAllServices(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllServices`);
  }

  getServiceById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetServiceById?id=${id}`);
  }

  insertServiceAsync(service: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertService`, service);
  }

  updateServiceAsync(service: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateService`, service);
  }

  toggleServiceStatus(id: number): Observable<any> {
    return this.http.put(`${this.baseUrl}/ToggleServiceStatus?id=${id}`, {});
  }
}
