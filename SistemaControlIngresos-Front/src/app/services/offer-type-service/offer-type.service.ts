import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class OfferTypeService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/OfferType';

  getAllOfferTypes(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllOfferTypes`);
  }

  getOfferTypeById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetOfferTypeById?id=${id}`);
  }

  insertOfferTypeAsync(type: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertOfferType`, type);
  }

  updateOfferTypeAsync(type: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateOfferType`, type);
  }

  toggleOfferTypeStatus(id: number): Observable<any> {
    return this.http.put(`${this.baseUrl}/ToggleOfferTypeStatus?id=${id}`, {});
  }
}
