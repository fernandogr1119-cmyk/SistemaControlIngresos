import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class OfferService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/Offer';
  private serviceRelationUrl = environment.url + '/OfferService';

  getAllOffers(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllOffers`);
  }

  getOfferById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetOfferById?id=${id}`);
  }

  insertOfferAsync(offer: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertOffer`, offer);
  }

  updateOfferAsync(offer: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateOffer`, offer);
  }

  deleteOfferAsync(id: number): Observable<any> {
    return this.http.delete(`${this.baseUrl}/DeleteOffer?id=${id}`);
  }

  getServicesByOfferId(idOffer: number): Observable<any[]> {
    return this.http.get<any[]>(`${this.serviceRelationUrl}/GetServicesByOfferId?idOffer=${idOffer}`);
  }

  insertOfferService(payload: any): Observable<any> {
    return this.http.post(`${this.serviceRelationUrl}/InsertOfferService`, payload);
  }

  deleteOfferService(idOffer: number, idService: number): Observable<any> {
    return this.http.delete(`${this.serviceRelationUrl}/DeleteOfferService?idOffer=${idOffer}&idService=${idService}`);
  }
}
