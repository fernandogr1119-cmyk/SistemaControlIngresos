import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from 'src/environments/URL-API';

@Injectable({
  providedIn: 'root'
})
export class ContestService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/Contest';
  private serviceRelationUrl = environment.url + '/ContestService';
  private bidderRelationUrl = environment.url + '/ContestBidder';

  getAllContests(): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllContests`);
  }

  getContestById(id: number): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/GetContestById?id=${id}`);
  }

  insertContestAsync(contest: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/InsertContest`, contest);
  }

  updateContestAsync(contest: any): Observable<any> {
    return this.http.put(`${this.baseUrl}/UpdateContest`, contest);
  }

  deleteContestAsync(id: number): Observable<any> {
    return this.http.delete(`${this.baseUrl}/DeleteContest?id=${id}`);
  }

  getServicesByContestId(idContest: number): Observable<any[]> {
    return this.http.get<any[]>(`${this.serviceRelationUrl}/GetServicesByContestId?idContest=${idContest}`);
  }

  insertContestService(payload: any): Observable<any> {
    return this.http.post(`${this.serviceRelationUrl}/InsertContestService`, payload);
  }

  deleteContestService(idContest: number, idService: number): Observable<any> {
    return this.http.delete(`${this.serviceRelationUrl}/DeleteContestService?idContest=${idContest}&idService=${idService}`);
  }

  getContestBidders(idContest: number): Observable<any[]> {
    return this.http.get<any[]>(`${this.bidderRelationUrl}/GetContestBidders?idContest=${idContest}`);
  }

  insertContestBidder(payload: any): Observable<any> {
    return this.http.post(`${this.bidderRelationUrl}/InsertContestBidder`, payload);
  }

  updateContestBidder(payload: any): Observable<any> {
    return this.http.put(`${this.bidderRelationUrl}/UpdateContestBidder`, payload);
  }

  deleteContestBidder(idContest: number, idBidder: number): Observable<any> {
    return this.http.delete(`${this.bidderRelationUrl}/DeleteContestBidder?idContest=${idContest}&idBidder=${idBidder}`);
  }
}
