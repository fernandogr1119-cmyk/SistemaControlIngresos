import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class BidderService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/Bidder';

  getAllBidders(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllBidders`);
  }

  getBidderById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetBidderById?id=${id}`);
  }

  insertBidderAsync(bidder: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertBidder`, bidder);
  }

  updateBidderAsync(bidder: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateBidder`, bidder);
  }

  toggleBidderStatus(id: number): Observable<any> {
    return this.http.put(`${this.baseUrl}/ToggleBidderStatus?id=${id}`, {});
  }
}
