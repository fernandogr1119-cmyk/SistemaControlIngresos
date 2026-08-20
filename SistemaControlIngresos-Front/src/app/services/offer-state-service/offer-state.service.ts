import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class OfferStateService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/OfferState';

  getAllOfferStates(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllOfferStates`);
  }

  getOfferStateById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetOfferStateById?id=${id}`);
  }

  insertOfferStateAsync(state: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertOfferState`, state);
  }

  updateOfferStateAsync(state: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateOfferState`, state);
  }

  toggleOfferStateStatus(id: number): Observable<any> {
    return this.http.put(`${this.baseUrl}/ToggleOfferStateStatus?id=${id}`, {});
  }
}
