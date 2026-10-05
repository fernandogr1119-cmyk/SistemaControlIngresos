import { environment } from 'src/environments/URL-API';
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({
  providedIn: 'root'
})
export class ReportsService {
  constructor(private http: HttpClient) { }

  private baseUrl = environment.url + '/Reports';

  getProjectReportByMonth(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetProjectReportByMonth`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getProjectReportByStatus(p_is_facturado: boolean, p_year: number): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetProjectReportByStatus`, {
      params: {
        p_is_facturado: p_is_facturado.toString(),
        p_year: p_year.toString()
      }
    });
  }

  getProjectReportByTypeWorkAndClient(p_type_work_id: number, p_client_id: number, dateBegin: string, dateEnd: string): Observable<any> {
    return this.http.get<any>(`${this.baseUrl}/ReportGetProjectReportByTypeWorkAndClient`, {
      params: {
        p_type_work_id: p_type_work_id.toString(),
        p_client_id: p_client_id.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getTotalEarningsMinusAmount(p_year: number, p_client_id: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetTotalEarningsMinusAmount`, {
      params: {
        p_year: p_year.toString(),
        p_client_id: p_client_id.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getEarningsInColones(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetEarningsInColones`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getEarningsInDollars(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetEarningsInDollars`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getConsolidatedEarningsInColones(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetConsolidatedEarningsInColones`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getControlClients(p_year: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportControlClients`, {
      params: {
        p_year: p_year.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getProjectSector(p_type_sector: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetProjectReportByTypeSector`, {
      params: {
        p_type_sector: p_type_sector.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getAllIncomeDistributionReport(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/GetAllIncomesReport`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  // Reportes de Ofertas y Concursos
  getOffersByService(p_id_service: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetOffersByService`, {
      params: {
        p_id_service: p_id_service.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getContestsByService(p_id_service: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetContestsByService`, {
      params: {
        p_id_service: p_id_service.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getServicesNotContracted(dateBegin: string, dateEnd: string, p_origen: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetServicesNotContracted`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString(),
        p_origen: p_origen.toString()
      }
    });
  }

  getOffersByMountRange(p_min_mount: number, p_max_mount: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetOffersByMountRange`, {
      params: {
        p_min_mount: p_min_mount.toString(),
        p_max_mount: p_max_mount.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getOffersContestParticipation(p_id_bidder: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetOffersContestParticipation`, {
      params: {
        p_id_bidder: p_id_bidder.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getBiddersByContest(p_min_mount: number, p_max_mount: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetBiddersByContest`, {
      params: {
        p_min_mount: p_min_mount.toString(),
        p_max_mount: p_max_mount.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getClientHistory(p_ID_CLIENT: number, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetClientHistory`, {
      params: {
        p_ID_CLIENT: p_ID_CLIENT.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getMonthlyStats(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportMonthlyStats`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getMonthlyDetail(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportMonthlyDetail`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getOffersByState(p_estado: string, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetOffersByState`, {
      params: {
        p_estado: p_estado.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getContestsByState(p_estado: string, dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportGetContestsByState`, {
      params: {
        p_estado: p_estado.toString(),
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getContestMonthlyStats(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportContestMonthlyStats`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getContestMonthlyDetail(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportContestMonthlyDetail`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getOfferStatsBySector(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportOfferStatsBySector`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

  getContestStatsBySector(dateBegin: string, dateEnd: string): Observable<any[]> {
    return this.http.get<any[]>(`${this.baseUrl}/ReportContestStatsBySector`, {
      params: {
        p_start_date: dateBegin.toString(),
        p_end_date: dateEnd.toString()
      }
    });
  }

}
